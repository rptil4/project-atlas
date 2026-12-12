package com.projectatlas.repository;

import com.projectatlas.entity.RecurringBill;


import java.util.List;

public interface RecurringBillRepository
        extends OwnedRepository<RecurringBill> {

    List<RecurringBill> findByActiveTrueAndOwnerEmail(String ownerEmail);
}