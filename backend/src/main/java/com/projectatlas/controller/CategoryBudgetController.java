package com.projectatlas.controller;

import com.projectatlas.entity.CategoryBudget;
import com.projectatlas.repository.CategoryBudgetRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@RestController
@RequestMapping("/api/v1/category-budgets")
@CrossOrigin(origins = "*")
public class CategoryBudgetController {

    private final CategoryBudgetRepository repository;

    public CategoryBudgetController(CategoryBudgetRepository repository) {
        this.repository = repository;
    }

    @PostMapping
    public CategoryBudget save(@RequestBody CategoryBudget request) {
        // Resolve the authenticated account before reading or writing data.
        String ownerEmail = CurrentAccount.email();

        if (request.getCategory() == null || request.getCategory().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Category is required");
        }
        if (request.getMonth() == null || !request.getMonth().matches("\\d{4}-\\d{2}")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Month must use YYYY-MM format");
        }
        if (!Double.isFinite(request.getAmount()) || request.getAmount() <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Budget amount must be greater than zero");
        }

        // Never accept ownerEmail from the request body. OwnedEntity assigns it
        // from the authenticated Spring Security principal on insert.
        return repository
                .findByCategoryAndMonthAndOwnerEmail(
                        request.getCategory().trim(), request.getMonth(), ownerEmail)
                .map(existing -> {
                    existing.setAmount(request.getAmount());
                    return repository.save(existing);
                })
                .orElseGet(() -> {
                    CategoryBudget budget = new CategoryBudget();
                    budget.setCategory(request.getCategory().trim());
                    budget.setMonth(request.getMonth());
                    budget.setAmount(request.getAmount());
                    return repository.save(budget);
                });
    }

    @GetMapping
    public List<CategoryBudget> getAll(@RequestParam String month) {
        return repository.findByMonthAndOwnerEmail(month, CurrentAccount.email());
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        repository.findByIdAndOwnerEmail(id, CurrentAccount.email())
                .ifPresent(repository::delete);
    }
}
