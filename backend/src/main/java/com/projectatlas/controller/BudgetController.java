package com.projectatlas.controller;

import com.projectatlas.entity.Budget;
import com.projectatlas.repository.BudgetRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/budgets")
@CrossOrigin(origins = "*")
public class BudgetController {

    private final BudgetRepository budgetRepository;

    public BudgetController(BudgetRepository budgetRepository) {
        this.budgetRepository = budgetRepository;
    }

   @PostMapping
public Budget createBudget(@RequestBody Budget budget) {
    return budgetRepository.findByMonthAndOwnerEmail(budget.getMonth(), CurrentAccount.email())
            .map(existing -> {
                existing.setAmount(budget.getAmount());
                return budgetRepository.save(existing);
            })
            .orElseGet(() -> budgetRepository.save(budget));
}

    @GetMapping
    public List<Budget> getBudgets() {
        return budgetRepository.findAllByOwnerEmail(CurrentAccount.email());
    }

    @GetMapping("/{month}")
    public Budget getBudget(@PathVariable String month) {
        return budgetRepository.findByMonthAndOwnerEmail(month, CurrentAccount.email()).orElse(null);
    }
    @DeleteMapping("/{id}")
public void deleteBudget(@PathVariable Long id) {
    budgetRepository.findByIdAndOwnerEmail(id, CurrentAccount.email()).ifPresent(budgetRepository::delete);
}
}