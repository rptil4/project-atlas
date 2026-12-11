package com.projectatlas.repository;

import com.projectatlas.entity.CategoryBudget;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CategoryBudgetRepository
        extends JpaRepository<CategoryBudget, Long> {

    List<CategoryBudget> findByMonth(String month);

    Optional<CategoryBudget> findByCategoryAndMonth(
            String category,
            String month
    );
}