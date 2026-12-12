-- MANUAL, REVIEWED ONE-TIME MIGRATION ONLY.
-- Replace the email below with the verified owner of the existing Atlas data.
-- Run only after the application has created owner_email columns and the
-- matching account exists in atlas_users. Never run with an unverified email.
BEGIN;

DO $$
DECLARE
    verified_owner_email text := lower('REPLACE_WITH_VERIFIED_OWNER_EMAIL');
BEGIN
    IF verified_owner_email = 'replace_with_verified_owner_email'
       OR NOT EXISTS (SELECT 1 FROM atlas_users WHERE lower(email) = verified_owner_email) THEN
        RAISE EXCEPTION 'Set a verified existing Atlas account email before claiming legacy data';
    END IF;

    UPDATE expenses SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE incomes SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE budgets SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE category_budgets SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE debts SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE people SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE payment_methods SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE recurring_bills SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE groups SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE group_expenses SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE group_expense_shares SET owner_email = verified_owner_email WHERE owner_email IS NULL;
    UPDATE categories SET owner_email = verified_owner_email
      WHERE owner_email IS NULL AND system = false;
END $$;

COMMIT;
