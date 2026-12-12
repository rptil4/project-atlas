package com.projectatlas.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "expenses")
public class Expense extends OwnedEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Double amount;

    @Column(nullable = false)
    private String category;
@Column
private Long paymentMethodId;
    private String note;

    @Column(nullable = false)
    private LocalDateTime createdAt;

    public Expense() {
    }
public Long getPaymentMethodId() {
    return paymentMethodId;
}

public void setPaymentMethodId(Long paymentMethodId) {
    this.paymentMethodId = paymentMethodId;
}public Expense(
        Double amount,
        String category,
        String note,
        Long paymentMethodId) {

    this.amount = amount;
    this.category = category;
    this.note = note;
    this.paymentMethodId = paymentMethodId;
    this.createdAt = LocalDateTime.now();
}

    public Long getId() {
        return id;
    }

    public Double getAmount() {
        return amount;
    }

    public void setAmount(Double amount) {
        this.amount = amount;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
}