package com.projectatlas.controller;

import com.projectatlas.entity.CategoryBudget;
import com.projectatlas.repository.CategoryBudgetRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/category-budgets")
@CrossOrigin(origins = "*")
public class CategoryBudgetController {

    private final CategoryBudgetRepository repository;

    public CategoryBudgetController(
            CategoryBudgetRepository repository) {
        this.repository = repository;
    }

    @PostMapping
    public CategoryBudget save(
            @RequestBody CategoryBudget budget) {

        return repository
                .findByCategoryAndMonthAndOwnerEmail(budget.getCategory(), budget.getMonth(), CurrentAccount.email())
                .map(existing -> {
                    existing.setAmount(budget.getAmount());
                    return repository.save(existing);
                })
                .orElseGet(() -> repository.save(budget));
    }

    @GetMapping
    public List<CategoryBudget> getAll(
            @RequestParam String month) {

        return repository.findByMonthAndOwnerEmail(month, CurrentAccount.email());
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        repository.findByIdAndOwnerEmail(id, CurrentAccount.email()).ifPresent(repository::delete);
    }
}