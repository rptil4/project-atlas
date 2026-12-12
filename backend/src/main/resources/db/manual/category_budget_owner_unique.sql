-- Run once against the Railway PostgreSQL database before deploying the
-- CategoryBudget entity change. The old unique key omitted owner_email, so one
-- user's category/month could block another user's budget.
DO $$
DECLARE
    constraint_row RECORD;
BEGIN
    FOR constraint_row IN
        SELECT con.conname
        FROM pg_constraint con
        JOIN pg_class rel ON rel.oid = con.conrelid
        JOIN pg_namespace ns ON ns.oid = rel.relnamespace
        WHERE rel.relname = 'category_budgets'
          AND con.contype = 'u'
          AND (
              SELECT array_agg(att.attname::text ORDER BY att.attname::text)
              FROM unnest(con.conkey) AS key(attnum)
              JOIN pg_attribute att
                ON att.attrelid = rel.oid
               AND att.attnum = key.attnum
          ) = ARRAY['category', 'month']::text[]
    LOOP
        EXECUTE format(
            'ALTER TABLE category_budgets DROP CONSTRAINT %I',
            constraint_row.conname
        );
    END LOOP;
END $$;

ALTER TABLE category_budgets
    ADD CONSTRAINT uq_category_budgets_owner_category_month
    UNIQUE (category, month, owner_email);
