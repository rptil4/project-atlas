package com.projectatlas.repository;

import com.projectatlas.entity.RecurringBill;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface RecurringBillRepository
        extends JpaRepository<RecurringBill, Long> {

    List<RecurringBill> findByActiveTrue();
}