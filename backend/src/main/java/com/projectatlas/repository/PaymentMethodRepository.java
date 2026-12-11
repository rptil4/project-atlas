package com.projectatlas.repository;

import com.projectatlas.entity.PaymentMethod;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PaymentMethodRepository
        extends JpaRepository<PaymentMethod, Long> {
}