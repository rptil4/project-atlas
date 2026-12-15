package com.projectatlas.entity;

import jakarta.persistence.Column;
import jakarta.persistence.MappedSuperclass;
import jakarta.persistence.PrePersist;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

/**
 * Tenant ownership for personal Atlas records. Legacy rows remain unowned and
 * are intentionally not claimable implicitly by a newly registered account.
 */
@MappedSuperclass
public abstract class OwnedEntity {
    @Column(name = "owner_email", length = 254, updatable = false)
    private String ownerEmail;

    public String getOwnerEmail() { return ownerEmail; }

    public void setOwnerEmail(String ownerEmail) { this.ownerEmail = ownerEmail; }

    protected boolean isGlobalRecord() { return false; }

    @PrePersist
    protected void assignOwner() {
        if (isGlobalRecord() || ownerEmail != null) return;
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.isAuthenticated()
                && auth.getPrincipal() instanceof String email
                && !"anonymousUser".equals(email)) {
            ownerEmail = email;
        }
    }
}
