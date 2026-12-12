package com.projectatlas.controller;

import com.projectatlas.entity.Expense;
import com.projectatlas.repository.ExpenseRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/expenses")
@CrossOrigin(origins = "*")
public class ExpenseController {

    private final ExpenseRepository expenseRepository;

    public ExpenseController(ExpenseRepository expenseRepository) {
        this.expenseRepository = expenseRepository;
    }

    @PostMapping
    public Expense createExpense(@RequestBody Expense expense) {
        return expenseRepository.save(expense);
    }

    @GetMapping
    public List<Expense> getExpenses() {
        return expenseRepository.findAllByOwnerEmail(CurrentAccount.email());
    }

    @PutMapping("/{id}")
    public Expense updateExpense(
            @PathVariable Long id,
            @RequestBody Expense request) {

        Expense expense = expenseRepository.findByIdAndOwnerEmail(id, CurrentAccount.email())
                .orElseThrow(() -> new RuntimeException("Expense not found"));

        expense.setAmount(request.getAmount());
        expense.setCategory(request.getCategory());
        expense.setPaymentMethodId(request.getPaymentMethodId());
        expense.setNote(request.getNote());

        return expenseRepository.save(expense);
    }

    @DeleteMapping("/{id}")
    public void deleteExpense(@PathVariable Long id) {
        expenseRepository.findByIdAndOwnerEmail(id, CurrentAccount.email()).ifPresent(expenseRepository::delete);
    }
}
