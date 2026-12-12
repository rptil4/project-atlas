package com.projectatlas.repository;

import com.projectatlas.entity.CategoryBudget;


import java.util.List;
import java.util.Optional;

public interface CategoryBudgetRepository
        extends OwnedRepository<CategoryBudget> {

    List<CategoryBudget> findByMonthAndOwnerEmail(String month, String ownerEmail);

    Optional<CategoryBudget> findByCategoryAndMonthAndOwnerEmail(String category, String month, String ownerEmail);
}