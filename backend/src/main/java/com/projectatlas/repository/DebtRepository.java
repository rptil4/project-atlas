package com.projectatlas.repository;

import com.projectatlas.entity.Debt;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface DebtRepository extends JpaRepository<Debt, Long> {

    List<Debt> findBySettledFalseOrderByDateDesc();
}
