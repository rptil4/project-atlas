package com.projectatlas.controller;

import com.projectatlas.entity.Category;
import com.projectatlas.repository.CategoryRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/categories")
@CrossOrigin
public class CategoryController {

    private final CategoryRepository categoryRepository;

    public CategoryController(CategoryRepository categoryRepository) {
        this.categoryRepository = categoryRepository;
    }

    @GetMapping
    public List<Category> getCategories() {
        return categoryRepository.findAllByOwnerEmailOrSystemTrueOrderByNameAsc(CurrentAccount.email());
    }

    @PostMapping
    public ResponseEntity<?> createCategory(@RequestBody Category category) {

        String name = category.getName() == null
                ? ""
                : category.getName().trim();

        if (name.isEmpty()) {
            return ResponseEntity.badRequest()
                    .body("Category name is required");
        }

        if ((categoryRepository.existsByNameIgnoreCaseAndSystemTrue(name) || categoryRepository.existsByNameIgnoreCaseAndOwnerEmail(name, CurrentAccount.email()))) {
            return ResponseEntity.badRequest()
                    .body("Category already exists");
        }

        Category newCategory = new Category(name, false);

        return ResponseEntity.ok(
                categoryRepository.save(newCategory)
        );
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> updateCategory(
            @PathVariable Long id,
            @RequestBody Category request) {

        return categoryRepository.findByIdAndOwnerEmail(id, CurrentAccount.email())
                .map(existing -> {

                    if (existing.isSystem()) {
                        return ResponseEntity.badRequest()
                                .body("Default categories cannot be edited");
                    }

                    String name = request.getName() == null
                            ? ""
                            : request.getName().trim();

                    if (name.isEmpty()) {
                        return ResponseEntity.badRequest()
                                .body("Category name is required");
                    }

                    existing.setName(name);

                    return ResponseEntity.ok(
                            categoryRepository.save(existing)
                    );
                })
                .orElseGet(() ->
                        ResponseEntity.notFound().build()
                );
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteCategory(
            @PathVariable Long id) {

        return categoryRepository.findByIdAndOwnerEmail(id, CurrentAccount.email())
                .map(category -> {

                    if (category.isSystem()) {
                        return ResponseEntity.badRequest()
                                .body("Default categories cannot be deleted");
                    }

                    categoryRepository.delete(category);

                    return ResponseEntity.ok().build();
                })
                .orElseGet(() ->
                        ResponseEntity.notFound().build()
                );
    }
}