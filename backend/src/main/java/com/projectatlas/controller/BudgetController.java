package com.projectatlas.controller;

import com.projectatlas.entity.Budget;
import com.projectatlas.repository.BudgetRepository;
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
    return budgetRepository.findByMonth(budget.getMonth())
            .map(existing -> {
                existing.setAmount(budget.getAmount());
                return budgetRepository.save(existing);
            })
            .orElseGet(() -> budgetRepository.save(budget));
}

    @GetMapping
    public List<Budget> getBudgets() {
        return budgetRepository.findAll();
    }

    @GetMapping("/{month}")
    public Budget getBudget(@PathVariable String month) {
        return budgetRepository.findByMonth(month).orElse(null);
    }
    @DeleteMapping("/{id}")
public void deleteBudget(@PathVariable Long id) {
    budgetRepository.deleteById(id);
}
}