package com.projectatlas.repository;

import com.projectatlas.entity.GroupExpense;


import java.util.List;

public interface GroupExpenseRepository
        extends OwnedRepository<GroupExpense> {

    List<GroupExpense> findByGroupIdAndOwnerEmailOrderByCreatedAtDesc(Long groupId, String ownerEmail);
}
