package com.projectatlas.service;

import com.projectatlas.entity.Group;
import com.projectatlas.entity.GroupExpense;
import com.projectatlas.entity.GroupExpenseShare;
import com.projectatlas.entity.Person;
import com.projectatlas.repository.GroupExpenseRepository;
import com.projectatlas.repository.GroupExpenseShareRepository;
import com.projectatlas.security.CurrentAccount;
import com.projectatlas.repository.GroupRepository;
import com.projectatlas.repository.PersonRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
public class GroupService {

    private final GroupRepository groupRepository;
    private final GroupExpenseRepository expenseRepository;
    private final GroupExpenseShareRepository shareRepository;
    private final PersonRepository personRepository;

    public GroupService(
            GroupRepository groupRepository,
            GroupExpenseRepository expenseRepository,
            GroupExpenseShareRepository shareRepository,
            PersonRepository personRepository) {

        this.groupRepository = groupRepository;
        this.expenseRepository = expenseRepository;
        this.shareRepository = shareRepository;
        this.personRepository = personRepository;
    }

    // =========================================================
    // GROUPS
    // =========================================================

    public Group createGroup(String name, List<Long> memberIds) {

        if (name == null || name.trim().isEmpty()) {
            throw new IllegalArgumentException("Group name is required");
        }

        Group group = new Group();
        group.setName(name.trim());

        if (memberIds != null) {
            for (Long personId : memberIds) {

                if (personId == null) {
                    continue;
                }

                Person person = personRepository.findByIdAndOwnerEmail(personId, CurrentAccount.email())
                        .orElseThrow(() ->
                                new RuntimeException(
                                        "Person not found: " + personId));

                if (!containsPerson(group, personId)) {
                    group.getMembers().add(person);
                }
            }
        }

        return groupRepository.save(group);
    }

    public Group getGroup(Long groupId) {

        return groupRepository.findByIdAndOwnerEmail(groupId, CurrentAccount.email())
                .orElseThrow(() ->
                        new RuntimeException("Group not found"));
    }

    public List<Group> getAllGroups() {
        return groupRepository.findAllByOwnerEmail(CurrentAccount.email());
    }

    public Group updateGroup(
            Long groupId,
            String name) {

        Group group = getGroup(groupId);

        if (name == null || name.trim().isEmpty()) {
            throw new IllegalArgumentException("Group name is required");
        }

        group.setName(name.trim());

        return groupRepository.save(group);
    }

    @Transactional
    public void deleteGroup(Long groupId) {

        Group group = getGroup(groupId);

        /*
         * Delete expenses first because they reference the group.
         */
        List<GroupExpense> expenses =
                expenseRepository.findByGroupIdAndOwnerEmailOrderByCreatedAtDesc(groupId, CurrentAccount.email());

        for (GroupExpense expense : expenses) {
            shareRepository.deleteAll(expense.getShares());
        }

        expenseRepository.deleteAll(expenses);

        group.getMembers().clear();
        groupRepository.save(group);

        groupRepository.delete(group);
    }

    // =========================================================
    // MEMBERS
    // =========================================================

    @Transactional
    public Group addMember(
            Long groupId,
            Long personId) {

        Group group = getGroup(groupId);

        Person person = personRepository.findByIdAndOwnerEmail(personId, CurrentAccount.email())
                .orElseThrow(() ->
                        new RuntimeException("Person not found"));

        if (!containsPerson(group, personId)) {
            group.getMembers().add(person);
        }

        return groupRepository.save(group);
    }

    @Transactional
    public Group removeMember(
            Long groupId,
            Long personId) {

        Group group = getGroup(groupId);

        group.getMembers().removeIf(
                person -> Objects.equals(person.getId(), personId)
        );

        return groupRepository.save(group);
    }

    private boolean containsPerson(
            Group group,
            Long personId) {

        return group.getMembers()
                .stream()
                .anyMatch(person ->
                        Objects.equals(person.getId(), personId));
    }

    // =========================================================
    // EXPENSE CREATION
    // =========================================================

  @Transactional
public GroupExpense createExpense(
        Long groupId,
        String description,
        Double amount,
        Long paidByPersonId,
        String splitType,
        List<Long> participantIds,
        List<ShareRequest> customShares) {

    Group group = getGroup(groupId);

    validateAmount(amount);

    if (description == null || description.trim().isEmpty()) {
        throw new IllegalArgumentException(
                "Expense description is required");
    }

    // null payer = You
    Person paidBy = null;

    if (paidByPersonId != null) {
        paidBy = personRepository.findByIdAndOwnerEmail(paidByPersonId, CurrentAccount.email())
                .orElseThrow(() ->
                        new RuntimeException("Payer person not found"));

        validateMember(group, paidByPersonId);
    }

    GroupExpense.SplitType type;

    try {
        type = GroupExpense.SplitType.valueOf(
                splitType.toUpperCase());
    } catch (Exception e) {
        throw new IllegalArgumentException(
                "Split type must be EQUAL or CUSTOM");
    }

    // Create and save the expense FIRST.
    GroupExpense expense = new GroupExpense();

    expense.setGroup(group);
    expense.setDescription(description.trim());
    expense.setAmount(roundMoney(amount));
    expense.setPaidBy(paidBy);
    expense.setSplitType(type);

    GroupExpense savedExpense = expenseRepository.save(expense);

    // Now create shares against the persisted expense.
    List<GroupExpenseShare> shares;

    if (type == GroupExpense.SplitType.EQUAL) {
        shares = createEqualShares(
                savedExpense,
                group,
                participantIds,
                amount);
    } else {
        shares = createCustomShares(
                savedExpense,
                group,
                customShares,
                amount);
    }

    // Explicitly persist every share.
    shareRepository.saveAll(shares);

    savedExpense.setShares(shares);

    return savedExpense;
} 

    // =========================================================
    // EQUAL SPLIT
    // =========================================================

    private List<GroupExpenseShare> createEqualShares(
            GroupExpense expense,
            Group group,
            List<Long> participantIds,
            Double totalAmount) {

        if (participantIds == null ||
                participantIds.isEmpty()) {

            throw new IllegalArgumentException(
                    "At least one participant is required");
        }

        /*
         * Remove duplicate participants while preserving order.
         *
         * null represents You.
         */
        List<Long> uniqueParticipants =
                new ArrayList<>();

        for (Long personId : participantIds) {

            if (!uniqueParticipants.contains(personId)) {
                uniqueParticipants.add(personId);
            }
        }

        for (Long personId : uniqueParticipants) {

            if (personId != null) {
                validateMember(group, personId);
            }
        }

        long totalCents = toCents(totalAmount);

        int participantCount =
                uniqueParticipants.size();

        long baseCents =
                totalCents / participantCount;

        long remainder =
                totalCents % participantCount;

        List<GroupExpenseShare> shares =
                new ArrayList<>();

        for (int i = 0;
             i < uniqueParticipants.size();
             i++) {

            /*
             * Example:
             *
             * ?100 / 3
             *
             * 33.34
             * 33.33
             * 33.33
             *
             * This guarantees the total is exactly ?100.
             */
            long cents =
                    baseCents +
                            (i < remainder ? 1 : 0);

            GroupExpenseShare share =
                    new GroupExpenseShare();

            share.setExpense(expense);

            Long personId =
                    uniqueParticipants.get(i);

            if (personId != null) {

                Person person =
                        personRepository.findById(personId)
                                .orElseThrow(() ->
                                        new RuntimeException(
                                                "Person not found"));

                share.setPerson(person);
            }

            share.setAmount(
                    fromCents(cents));

            shares.add(share);
        }

        return shares;
    }

    // =========================================================
    // CUSTOM SPLIT
    // =========================================================

    private List<GroupExpenseShare> createCustomShares(
            GroupExpense expense,
            Group group,
            List<ShareRequest> customShares,
            Double totalAmount) {

        if (customShares == null ||
                customShares.isEmpty()) {

            throw new IllegalArgumentException(
                    "Custom split requires shares");
        }

        long expectedCents =
                toCents(totalAmount);

        long actualCents = 0;

        Set<Long> seenPeople =
                new HashSet<>();

        List<GroupExpenseShare> shares =
                new ArrayList<>();

        boolean youAlreadyIncluded = false;

        for (ShareRequest request : customShares) {

            if (request == null) {
                throw new IllegalArgumentException(
                        "Invalid share");
            }

            validateAmount(request.amount());

            Long personId =
                    request.personId();

            if (personId == null) {

                if (youAlreadyIncluded) {
                    throw new IllegalArgumentException(
                            "You can appear only once");
                }

                youAlreadyIncluded = true;

            } else {

                validateMember(group, personId);

                if (!seenPeople.add(personId)) {
                    throw new IllegalArgumentException(
                            "A person can appear only once");
                }
            }

            long cents =
                    toCents(request.amount());

            actualCents += cents;

            GroupExpenseShare share =
                    new GroupExpenseShare();

            share.setExpense(expense);

            if (personId != null) {

                Person person =
                        personRepository.findById(personId)
                                .orElseThrow(() ->
                                        new RuntimeException(
                                                "Person not found"));

                share.setPerson(person);
            }

            share.setAmount(
                    fromCents(cents));

            shares.add(share);
        }

        if (actualCents != expectedCents) {

            throw new IllegalArgumentException(
                    "Custom shares must equal the expense total. " +
                    "Expected ?" + fromCents(expectedCents) +
                    " but received ?" + fromCents(actualCents));
        }

        return shares;
    }

    // =========================================================
    // EXPENSES
    // =========================================================

    public List<GroupExpense> getExpenses(Long groupId) {

        getGroup(groupId);

        return expenseRepository
                .findByGroupIdAndOwnerEmailOrderByCreatedAtDesc(groupId, CurrentAccount.email());
    }

    // =========================================================
    // BALANCES
    // =========================================================

@Transactional(readOnly = true)
public BalanceResponse calculateBalances(Long groupId) {

    Group group = getGroup(groupId);

    List<GroupExpense> expenses =
            expenseRepository.findByGroupIdAndOwnerEmailOrderByCreatedAtDesc(groupId, CurrentAccount.email());

    Map<Long, Long> balances =
            new LinkedHashMap<>();

    // null = You
    balances.put(null, 0L);

    for (Person person : group.getMembers()) {
        balances.put(person.getId(), 0L);
    }

    for (GroupExpense expense : expenses) {

        // -----------------------------------------
        // CREDIT THE PERSON WHO PAID
        // -----------------------------------------

        long paidCents = toCents(expense.getAmount());

        Long payerId =
                expense.getPaidBy() == null
                        ? null
                        : expense.getPaidBy().getId();

        balances.put(
                payerId,
                balances.getOrDefault(payerId, 0L)
                        + paidCents
        );

        // -----------------------------------------
        // LOAD SHARES DIRECTLY FROM DATABASE
        // -----------------------------------------

        List<GroupExpenseShare> shares =
                shareRepository.findAllByOwnerEmail(CurrentAccount.email())
                        .stream()
                        .filter(share ->
                                share.getExpense() != null
                                        && Objects.equals(
                                        share.getExpense().getId(),
                                        expense.getId()))
                        .toList();

        // -----------------------------------------
        // SUBTRACT WHAT EACH PERSON OWES
        // -----------------------------------------

        for (GroupExpenseShare share : shares) {

            Long personId =
                    share.getPerson() == null
                            ? null
                            : share.getPerson().getId();

            long shareCents =
                    toCents(share.getAmount());

            balances.put(
                    personId,
                    balances.getOrDefault(personId, 0L)
                            - shareCents
            );
        }
    }

    // -----------------------------------------
    // BUILD BALANCE RESPONSE
    // -----------------------------------------

    List<BalanceItem> balanceItems =
            new ArrayList<>();

    for (Map.Entry<Long, Long> entry :
            balances.entrySet()) {

        balanceItems.add(
                new BalanceItem(
                        entry.getKey(),
                        getDisplayName(
                                group,
                                entry.getKey()),
                        fromCents(entry.getValue())
                )
        );
    }

    // -----------------------------------------
    // SETTLEMENTS
    // -----------------------------------------

    List<Settlement> settlements =
            calculateSettlements(group, balances);

    return new BalanceResponse(
            balanceItems,
            settlements
    );
}
    // =========================================================
    // SIMPLIFIED SETTLEMENTS
    // =========================================================

    private List<Settlement> calculateSettlements(
            Group group,
            Map<Long, Long> balances) {

        List<BalanceNode> creditors =
                new ArrayList<>();

        List<BalanceNode> debtors =
                new ArrayList<>();

        for (Map.Entry<Long, Long> entry :
                balances.entrySet()) {

            long amount = entry.getValue();

            if (amount > 0) {

                creditors.add(
                        new BalanceNode(
                                entry.getKey(),
                                amount
                        )
                );

            } else if (amount < 0) {

                debtors.add(
                        new BalanceNode(
                                entry.getKey(),
                                -amount
                        )
                );
            }
        }

        List<Settlement> settlements =
                new ArrayList<>();

        int creditorIndex = 0;
        int debtorIndex = 0;

        while (creditorIndex < creditors.size()
                && debtorIndex < debtors.size()) {

            BalanceNode creditor =
                    creditors.get(creditorIndex);

            BalanceNode debtor =
                    debtors.get(debtorIndex);

            long amount =
                    Math.min(
                            creditor.amount,
                            debtor.amount
                    );

            settlements.add(
                    new Settlement(
                            debtor.id,
                            getDisplayName(
                                    group,
                                    debtor.id
                            ),
                            creditor.id,
                            getDisplayName(
                                    group,
                                    creditor.id
                            ),
                            fromCents(amount)
                    )
            );

            creditor.amount -= amount;
            debtor.amount -= amount;

            if (creditor.amount == 0) {
                creditorIndex++;
            }

            if (debtor.amount == 0) {
                debtorIndex++;
            }
        }

        return settlements;
    }

    // =========================================================
    // VALIDATION / HELPERS
    // =========================================================

    private void validateMember(
            Group group,
            Long personId) {

        if (!containsPerson(group, personId)) {

            throw new IllegalArgumentException(
                    "Person " + personId +
                    " is not a member of this group");
        }
    }

    private String getDisplayName(
            Group group,
            Long personId) {

        if (personId == null) {
            return "You";
        }

        return group.getMembers()
                .stream()
                .filter(person ->
                        Objects.equals(
                                person.getId(),
                                personId))
                .map(Person::getName)
                .findFirst()
                .orElse("Unknown");
    }

    private void validateAmount(Double amount) {

        if (amount == null ||
                amount <= 0 ||
                Double.isNaN(amount) ||
                Double.isInfinite(amount)) {

            throw new IllegalArgumentException(
                    "Amount must be greater than zero");
        }
    }

    private long toCents(Double amount) {

        return Math.round(amount * 100);
    }

    private Double fromCents(long cents) {

        return cents / 100.0;
    }

    private Double roundMoney(Double amount) {

        return fromCents(toCents(amount));
    }


    // =========================================================
    // REQUEST / RESPONSE RECORDS
    // =========================================================

    public record ShareRequest(
            Long personId,
            Double amount
    ) {
    }

    public record BalanceItem(
            Long personId,
            String person,
            Double balance
    ) {
    }

    public record Settlement(
            Long fromPersonId,
            String from,
            Long toPersonId,
            String to,
            Double amount
    ) {
    }

    public record BalanceResponse(
            List<BalanceItem> balances,
            List<Settlement> settlements
    ) {
    }

    private static class BalanceNode {

        private final Long id;
        private long amount;

        private BalanceNode(
                Long id,
                long amount) {

            this.id = id;
            this.amount = amount;
        }
    }
}
