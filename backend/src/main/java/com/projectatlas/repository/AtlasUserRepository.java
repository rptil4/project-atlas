package com.projectatlas.repository;

import com.projectatlas.entity.AtlasUser;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface AtlasUserRepository extends JpaRepository<AtlasUser, Long> {
    Optional<AtlasUser> findByEmailIgnoreCase(String email);
    boolean existsByEmailIgnoreCase(String email);
}