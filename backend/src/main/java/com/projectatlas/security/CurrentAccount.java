package com.projectatlas.security;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

public final class CurrentAccount {
    private CurrentAccount() {}
    public static String email() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !auth.isAuthenticated() || !(auth.getPrincipal() instanceof String email)
                || "anonymousUser".equals(email)) {
            throw new IllegalStateException("Authenticated Atlas account required");
        }
        return email;
    }
}