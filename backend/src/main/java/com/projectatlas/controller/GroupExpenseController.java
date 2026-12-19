package com.projectatlas.controller;

import com.projectatlas.entity.GroupExpense;
import com.projectatlas.entity.GroupExpenseShare;
import com.projectatlas.service.GroupService;
import com.projectatlas.service.GroupService.ShareRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/v1/groups/{groupId}/expenses")
@CrossOrigin(origins = "*")
public class GroupExpenseController {

    private final GroupService groupService;

    public GroupExpenseController(
            GroupService groupService) {

        this.groupService = groupService;
    }

    // =========================================================
    // GET GROUP EXPENSES
    // =========================================================

    @GetMapping
    public List<ExpenseResponse> getExpenses(
            @PathVariable Long groupId) {

        return groupService.getExpenses(groupId)
                .stream()
                .map(this::toResponse)
                .toList();
    }

    // =========================================================
    // CREATE GROUP EXPENSE
    // =========================================================

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ExpenseResponse createExpense(
            @PathVariable Long groupId,
            @RequestBody CreateExpenseRequest request) {

        GroupExpense expense =
                groupService.createExpense(
                        groupId,
                        request.description(),
                        request.amount(),
                        request.paidByPersonId(),
                        request.splitType(),
                        request.participantIds(),
                        (request.shares() == null ? List.<ShareRequestInput>of() : request.shares())
                                .stream()
                                .map(share ->
                                        new ShareRequest(
                                                share.personId(),
                                                share.amount()
                                        )
                                )
                                .toList()
                );

        return toResponse(expense);
    }

    // =========================================================
    // GET BALANCES + SETTLEMENTS
    // =========================================================

    @GetMapping("/balances")
    public GroupService.BalanceResponse getBalances(
            @PathVariable Long groupId) {

        return groupService.calculateBalances(groupId);
    }

    // =========================================================
    // RESPONSE MAPPING
    // =========================================================

    private ExpenseResponse toResponse(
            GroupExpense expense) {

        Long paidByPersonId =
                expense.getPaidBy() == null
                        ? null
                        : expense.getPaidBy().getId();

        String paidBy =
                expense.getPaidBy() == null
                        ? "You"
                        : expense.getPaidBy().getName();

        List<ShareResponse> shares =
                expense.getShares()
                        .stream()
                        .map(share -> {

                            Long personId =
                                    share.getPerson() == null
                                            ? null
                                            : share.getPerson().getId();

                            String person =
                                    share.getPerson() == null
                                            ? "You"
                                            : share.getPerson().getName();

                            return new ShareResponse(
                                    personId,
                                    person,
                                    share.getAmount()
                            );
                        })
                        .toList();

        return new ExpenseResponse(
                expense.getId(),
                expense.getDescription(),
                expense.getAmount(),
                paidByPersonId,
                paidBy,
                expense.getSplitType().name(),
                shares,
                expense.getCreatedAt()
        );
    }

    // =========================================================
    // REQUEST RECORDS
    // =========================================================

    public record CreateExpenseRequest(
            String description,
            Double amount,
            Long paidByPersonId,
            String splitType,
            List<Long> participantIds,
            List<ShareRequestInput> shares
    ) {
    }

    public record ShareRequestInput(
            Long personId,
            Double amount
    ) {
    }

    // =========================================================
    // RESPONSE RECORDS
    // =========================================================

    public record ExpenseResponse(
            Long id,
            String description,
            Double amount,
            Long paidByPersonId,
            String paidBy,
            String splitType,
            List<ShareResponse> shares,
            LocalDateTime createdAt
    ) {
    }

    public record ShareResponse(
            Long personId,
            String person,
            Double amount
    ) {
    }
}
