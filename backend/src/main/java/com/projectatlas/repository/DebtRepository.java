package com.projectatlas.repository;

import com.projectatlas.entity.Debt;


import java.util.List;

public interface DebtRepository extends OwnedRepository<Debt> {

    List<Debt> findBySettledFalseAndOwnerEmailOrderByDateDesc(String ownerEmail);
}
