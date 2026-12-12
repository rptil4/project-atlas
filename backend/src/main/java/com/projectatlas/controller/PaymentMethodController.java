package com.projectatlas.controller;

import com.projectatlas.entity.PaymentMethod;
import com.projectatlas.repository.PaymentMethodRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/payment-methods")
@CrossOrigin(origins = "*")
public class PaymentMethodController {

    private final PaymentMethodRepository repository;

    public PaymentMethodController(
            PaymentMethodRepository repository) {
        this.repository = repository;
    }

    @GetMapping
    public List<PaymentMethod> getAll() {
        return repository.findAllByOwnerEmail(CurrentAccount.email());
    }

    @PostMapping
    public PaymentMethod create(
            @RequestBody PaymentMethod paymentMethod) {
        return repository.save(paymentMethod);
    }

    @PutMapping("/{id}")
    public ResponseEntity<PaymentMethod> update(
            @PathVariable Long id,
            @RequestBody PaymentMethod updated) {

        return repository.findByIdAndOwnerEmail(id, CurrentAccount.email())
                .map(existing -> {
                    existing.setName(updated.getName());
                    existing.setType(updated.getType());
                    return ResponseEntity.ok(
                            repository.save(existing)
                    );
                })
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
            @PathVariable Long id) {

        if (!repository.existsByIdAndOwnerEmail(id, CurrentAccount.email())) {
            return ResponseEntity.notFound().build();
        }

        repository.findByIdAndOwnerEmail(id, CurrentAccount.email()).ifPresent(repository::delete);
        return ResponseEntity.noContent().build();
    }
}