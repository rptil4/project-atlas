package com.projectatlas.entity;

import jakarta.persistence.Column;
import jakarta.persistence.MappedSuperclass;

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
}
