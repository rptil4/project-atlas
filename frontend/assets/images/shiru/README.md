# Shiru mascot asset contract

This file records the approved mascot rules for the Shiru app revamp.

## Canonical character

Use only the user-approved original fluffy white dog reference image as the canonical source. Do not substitute Shin-chan/Shiro artwork, stock dogs, emoji dogs, clip art, or newly improvised dog illustrations.

The following visible details are locked and must not be redesigned:
- fluffy, fresh white coat and the same overall silhouette
- same face, eye placement, nose, muzzle, and expression style
- same floppy ears and proportions
- same teal collar and round tag with the letter "S"

## Allowed variations

Only pose, body orientation, and expression may vary when creating a new pose from the canonical reference. All variations must be recognizably the same dog. If a pose cannot be created while preserving the reference, reuse the canonical pose rather than inventing a new character.

## App integration rules

- Store approved mascot artwork under `frontend/assets/images/shiru/`.
- Use transparent-background WebP or PNG assets where possible.
- Keep one canonical master asset and name pose variants descriptively (for example, `shiru_master.webp`, `shiru_welcome.webp`, `shiru_success.webp`).
- Route all mascot rendering through one shared Flutter widget. Screens must not draw their own dog or load unrelated dog assets.
- Do not remove or replace financial flows as part of the visual refresh.
- Keep human profile avatars separate from the Shiru mascot.

## Important implementation gate

The approved generated reference artwork must be added to the repository before replacing the current welcome-gallery artwork or wiring the mascot into app screens. Do not approximate the approved image with a hand-drawn Flutter face: that would create a visibly different character.

This contract is intentionally documentation-only until the actual approved image file is available in the repository.