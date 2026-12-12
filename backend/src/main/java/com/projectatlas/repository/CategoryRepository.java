package com.projectatlas.repository;

import com.projectatlas.entity.Category;


import java.util.List;

public interface CategoryRepository extends OwnedRepository<Category> {

    List<Category> findAllByOwnerEmailOrSystemTrueOrderByNameAsc(String ownerEmail);
    boolean existsByNameIgnoreCaseAndOwnerEmail(String name, String ownerEmail);
    boolean existsByNameIgnoreCaseAndSystemTrue(String name);
}