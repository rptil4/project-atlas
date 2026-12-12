# Backend security and account isolation

## Authentication
- Register: `POST /api/v1/auth/register` with `email`, `displayName`, and a password of 12–72 characters.
- Login: `POST /api/v1/auth/login` with `email` and `password`.
- Send the returned access token as `Authorization: Bearer <token>`.
- Access tokens are signed with HS256 and expire after the configured number of seconds (default: 3600).

## Required deployment configuration
Set `ATLAS_JWT_SECRET` to a cryptographically random secret of at least 32 bytes before starting the backend. Never commit it or place it in the Flutter application. Keep `DB_URL`, `DB_USERNAME`, and `DB_PASSWORD` in the deployment secret store.

## Ownership model
Personal records carry an immutable `owner_email` assigned from the verified JWT principal during persistence. Request JSON cannot assign or change this owner. Reads, updates, and deletes use owner-scoped repository methods. Group membership is limited to people belonging to the same account; group expenses and shares carry the group creator's account owner.

System categories are shared. Custom categories and all other personal records are account-scoped.

## Existing data
Rows created before account ownership was introduced have a null `owner_email`. They are deliberately not exposed to newly registered accounts and are not automatically assigned to whichever account registers first. Before production rollout, identify the rightful owner and perform a reviewed one-time data migration. Do not run a blanket claim against an unknown first account.

## Rollout
Do not deploy until the Flutter client has registration/login and securely stores the access token, and the production JWT secret has been configured. Verify isolation with at least two accounts on the deployed database before enabling general access.
