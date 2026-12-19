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

        List<Long> allocations = GroupSplitMath.equalShares(totalCents, participantCount);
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
            long cents = allocations.get(i);

            GroupExpenseShare share =
                    new GroupExpenseShare();

            share.setExpense(expense);

            Long personId =
                    uniqueParticipants.get(i);

            if (personId != null) {

                Person person =
                        personRepository.findByIdAndOwnerEmail(personId, CurrentAccount.email())
                                .orElseThrow(() -> new RuntimeException("Person not found"));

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

            validateShareAmount(request.amount());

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
                        personRepository.findByIdAndOwnerEmail(personId, CurrentAccount.email())
                                .orElseThrow(() -> new RuntimeException("Person not found"));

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
                expenseRepository.findByGroupIdAndOwnerEmailOrderByCreatedAtDesc(
                        groupId, CurrentAccount.email());
        Map<Long, Long> balances = new LinkedHashMap<>();
        Map<Long, String> displayNames = new LinkedHashMap<>();
        balances.put(null, 0L);
        displayNames.put(null, "You");
        for (Person person : group.getMembers()) {
            balances.put(person.getId(), 0L);
            displayNames.put(person.getId(), person.getName());
        }

        // Load all account-owned shares once, rather than once per expense.
        Map<Long, List<GroupExpenseShare>> sharesByExpense = new HashMap<>();
        for (GroupExpenseShare share : shareRepository.findAllByOwnerEmail(CurrentAccount.email())) {
            if (share.getExpense() != null && share.getExpense().getId() != null) {
                sharesByExpense.computeIfAbsent(share.getExpense().getId(), ignored -> new ArrayList<>())
                        .add(share);
            }
        }

        for (GroupExpense expense : expenses) {
            Long payerId = expense.getPaidBy() == null ? null : expense.getPaidBy().getId();
            balances.merge(payerId, toCents(expense.getAmount()), Long::sum);
            if (expense.getPaidBy() != null) displayNames.put(payerId, expense.getPaidBy().getName());

            for (GroupExpenseShare share :
                    sharesByExpense.getOrDefault(expense.getId(), Collections.emptyList())) {
                Long personId = share.getPerson() == null ? null : share.getPerson().getId();
                balances.merge(personId, -toCents(share.getAmount()), Long::sum);
                if (share.getPerson() != null) displayNames.put(personId, share.getPerson().getName());
            }
        }

        List<BalanceItem> balanceItems = new ArrayList<>();
        for (Map.Entry<Long, Long> entry : balances.entrySet()) {
            balanceItems.add(new BalanceItem(entry.getKey(),
                    displayNames.getOrDefault(entry.getKey(), "Unknown"),
                    fromCents(entry.getValue())));
        }
        List<Settlement> settlements = new ArrayList<>();
        for (GroupSplitMath.Transfer transfer : GroupSplitMath.settlements(balances)) {
            settlements.add(new Settlement(
                    transfer.fromId(), displayNames.getOrDefault(transfer.fromId(), "Unknown"),
                    transfer.toId(), displayNames.getOrDefault(transfer.toId(), "Unknown"),
                    fromCents(transfer.amountCents())));
        }
        return new BalanceResponse(balanceItems, settlements);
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

        if (amount == null || amount <= 0 || !Double.isFinite(amount) || toCents(amount) <= 0) {

            throw new IllegalArgumentException(
                    "Amount must be greater than zero");
        }
    }

    private long toCents(Double amount) {
        return GroupSplitMath.toCents(amount);
    }

    private void validateShareAmount(Double amount) {
        if (amount == null || !Double.isFinite(amount) || amount < 0) {
            throw new IllegalArgumentException("Share amount must be zero or greater");
        }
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

}
