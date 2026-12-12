package com.projectatlas.controller;

import com.projectatlas.entity.Expense;
import com.projectatlas.repository.ExpenseRepository;
import com.projectatlas.repository.PaymentMethodRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/expenses")
@CrossOrigin(origins = "*")
public class ExpenseController {

    private final ExpenseRepository expenseRepository;
    private final PaymentMethodRepository paymentMethods;

    public ExpenseController(ExpenseRepository expenseRepository, PaymentMethodRepository paymentMethods) {
        this.expenseRepository = expenseRepository;
        this.paymentMethods = paymentMethods;
    }

    private void validatePaymentMethod(Long id) {
        if (id != null) {
            paymentMethods.findByIdAndOwnerEmail(id, CurrentAccount.email())
                    .orElseThrow(() -> new RuntimeException("Payment method not found"));
        }
    }

    @PostMapping
    public Expense createExpense(@RequestBody Expense expense) {
        validatePaymentMethod(expense.getPaymentMethodId());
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

        validatePaymentMethod(request.getPaymentMethodId());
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
