package com.projectatlas.repository;

import com.projectatlas.entity.Budget;


import java.util.Optional;

public interface BudgetRepository extends OwnedRepository<Budget> {

    Optional<Budget> findByMonthAndOwnerEmail(String month, String ownerEmail);
}