package com.projectatlas.repository;

import com.projectatlas.entity.OwnedEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.repository.NoRepositoryBean;
import java.util.List;
import java.util.Optional;

@NoRepositoryBean
public interface OwnedRepository<T extends OwnedEntity> extends JpaRepository<T, Long> {
    List<T> findAllByOwnerEmail(String ownerEmail);
    Optional<T> findByIdAndOwnerEmail(Long id, String ownerEmail);
    boolean existsByIdAndOwnerEmail(Long id, String ownerEmail);
}