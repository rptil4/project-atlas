package com.projectatlas.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "group_expense_shares")
public class GroupExpenseShare extends OwnedEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "expense_id", nullable = false)
    private GroupExpense expense;

    /*
     * null = current user ("You")
     */
    @ManyToOne
    @JoinColumn(name = "person_id")
    private Person person;

    @Column(nullable = false)
    private Double amount;

    public GroupExpenseShare() {
    }

    public Long getId() {
        return id;
    }

    public GroupExpense getExpense() {
        return expense;
    }

    public void setExpense(GroupExpense expense) {
        this.expense = expense;
    }

    public Person getPerson() {
        return person;
    }

    public void setPerson(Person person) {
        this.person = person;
    }

    public Double getAmount() {
        return amount;
    }

    public void setAmount(Double amount) {
        this.amount = amount;
    }
}
