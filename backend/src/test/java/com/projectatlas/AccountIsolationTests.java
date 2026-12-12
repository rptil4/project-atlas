package com.projectatlas;

import com.projectatlas.entity.Expense;
import com.projectatlas.repository.ExpenseRepository;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.AuthorityUtils;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.test.context.ActiveProfiles;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class AccountIsolationTests {
    @Autowired ExpenseRepository expenses;

    @AfterEach
    void clearSecurityContext() {
        SecurityContextHolder.clearContext();
        expenses.deleteAll();
    }

    @Test
    void personalExpensesAreVisibleOnlyToTheirOwner() {
        authenticate("alice@example.com");
        Expense alice = expenses.save(new Expense(125.0, "Food", "Alice lunch", null));

        authenticate("bob@example.com");
        Expense bob = expenses.save(new Expense(80.0, "Travel", "Bob cab", null));

        authenticate("alice@example.com");
        assertThat(expenses.findAllByOwnerEmail("alice@example.com"))
                .extracting(Expense::getId).containsExactly(alice.getId());
        assertThat(expenses.findByIdAndOwnerEmail(bob.getId(), "alice@example.com")).isEmpty();

        authenticate("bob@example.com");
        assertThat(expenses.findAllByOwnerEmail("bob@example.com"))
                .extracting(Expense::getId).containsExactly(bob.getId());
        assertThat(expenses.findByIdAndOwnerEmail(alice.getId(), "bob@example.com")).isEmpty();
    }

    private void authenticate(String email) {
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken(email, null,
                        AuthorityUtils.createAuthorityList("ROLE_USER")));
    }
}