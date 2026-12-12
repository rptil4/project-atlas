package com.projectatlas.entity;

import jakarta.persistence.*;

@Entity
@Table(
    name = "category_budgets",
    uniqueConstraints = {
        @UniqueConstraint(columnNames = {"category", "month", "owner_email"})
    }
)
public class CategoryBudget extends OwnedEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String category;

    @Column(nullable = false)
    private double amount;

    @Column(nullable = false)
    private String month;

    public CategoryBudget() {
    }

    public Long getId() {
        return id;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public double getAmount() {
        return amount;
    }

    public void setAmount(double amount) {
        this.amount = amount;
    }

    public String getMonth() {
        return month;
    }

    public void setMonth(String month) {
        this.month = month;
    }
}