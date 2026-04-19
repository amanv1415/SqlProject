-- Smart Expense Tracker - Advanced SQL Features (PostgreSQL)
-- Run after schema.sql and sample_data.sql

-- Trigger 1 + Trigger 2 support: recompute budget spent and generate budget-exceeded alerts
CREATE OR REPLACE FUNCTION fn_recompute_budget_and_alert()
RETURNS TRIGGER AS $$
DECLARE
    v_user_id BIGINT;
    v_category_id BIGINT;
    v_txn_date DATE;
    v_month_start DATE;
    v_budget_id BIGINT;
    v_budget_amount NUMERIC(12,2);
    v_spent NUMERIC(12,2);
BEGIN
    v_user_id := COALESCE(NEW.user_id, OLD.user_id);
    v_category_id := COALESCE(NEW.category_id, OLD.category_id);
    v_txn_date := COALESCE(NEW.transaction_date, OLD.transaction_date);
    v_month_start := date_trunc('month', v_txn_date)::date;

    -- Only expense transactions affect budget usage
    SELECT b.budget_id, b.budget_amount
    INTO v_budget_id, v_budget_amount
    FROM budgets b
    WHERE b.user_id = v_user_id
      AND b.category_id = v_category_id
      AND b.month_start_date = v_month_start
    LIMIT 1;

    IF v_budget_id IS NULL THEN
        RETURN COALESCE(NEW, OLD);
    END IF;

    SELECT COALESCE(SUM(t.amount), 0)
    INTO v_spent
    FROM transactions t
    WHERE t.user_id = v_user_id
      AND t.category_id = v_category_id
      AND t.transaction_type = 'EXPENSE'
      AND date_trunc('month', t.transaction_date)::date = v_month_start;

    UPDATE budgets
    SET spent_amount = v_spent
    WHERE budget_id = v_budget_id;

    -- Trigger 2 behavior: log alert when budget exceeded (avoid duplicates)
    IF v_spent > v_budget_amount THEN
        IF NOT EXISTS (
            SELECT 1
            FROM budget_alerts ba
            WHERE ba.budget_id = v_budget_id
              AND ba.month_start_date = v_month_start
        ) THEN
            INSERT INTO budget_alerts (
                budget_id,
                user_id,
                category_id,
                month_start_date,
                spent_amount,
                budget_amount,
                alert_message
            ) VALUES (
                v_budget_id,
                v_user_id,
                v_category_id,
                v_month_start,
                v_spent,
                v_budget_amount,
                'Budget exceeded for this category in the selected month.'
            );
        END IF;
    END IF;

    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- Trigger 1: keep budget spent_amount in sync after every transaction change
DROP TRIGGER IF EXISTS trg_transactions_recompute_budget_ins ON transactions;
CREATE TRIGGER trg_transactions_recompute_budget_ins
AFTER INSERT ON transactions
FOR EACH ROW
EXECUTE FUNCTION fn_recompute_budget_and_alert();

DROP TRIGGER IF EXISTS trg_transactions_recompute_budget_upd ON transactions;
CREATE TRIGGER trg_transactions_recompute_budget_upd
AFTER UPDATE ON transactions
FOR EACH ROW
EXECUTE FUNCTION fn_recompute_budget_and_alert();

DROP TRIGGER IF EXISTS trg_transactions_recompute_budget_del ON transactions;
CREATE TRIGGER trg_transactions_recompute_budget_del
AFTER DELETE ON transactions
FOR EACH ROW
EXECUTE FUNCTION fn_recompute_budget_and_alert();

-- Stored Function 1: Monthly summary report for a user
CREATE OR REPLACE FUNCTION sp_get_monthly_summary(
    p_user_id BIGINT,
    p_year INT,
    p_month INT
)
RETURNS TABLE (
    total_income NUMERIC(12,2),
    total_expense NUMERIC(12,2),
    total_savings NUMERIC(12,2),
    savings_rate_pct NUMERIC(6,2)
) AS $$
BEGIN
    RETURN QUERY
    WITH month_txns AS (
        SELECT amount, transaction_type
        FROM transactions
        WHERE user_id = p_user_id
          AND EXTRACT(YEAR FROM transaction_date) = p_year
          AND EXTRACT(MONTH FROM transaction_date) = p_month
    )
    SELECT
        COALESCE(SUM(CASE WHEN transaction_type = 'INCOME' THEN amount END), 0)::NUMERIC(12,2) AS total_income,
        COALESCE(SUM(CASE WHEN transaction_type = 'EXPENSE' THEN amount END), 0)::NUMERIC(12,2) AS total_expense,
        (
            COALESCE(SUM(CASE WHEN transaction_type = 'INCOME' THEN amount END), 0)
            - COALESCE(SUM(CASE WHEN transaction_type = 'EXPENSE' THEN amount END), 0)
        )::NUMERIC(12,2) AS total_savings,
        CASE
            WHEN COALESCE(SUM(CASE WHEN transaction_type = 'INCOME' THEN amount END), 0) = 0 THEN 0
            ELSE (
                (
                    COALESCE(SUM(CASE WHEN transaction_type = 'INCOME' THEN amount END), 0)
                    - COALESCE(SUM(CASE WHEN transaction_type = 'EXPENSE' THEN amount END), 0)
                )
                / COALESCE(SUM(CASE WHEN transaction_type = 'INCOME' THEN amount END), 0)
            ) * 100
        END::NUMERIC(6,2) AS savings_rate_pct
    FROM month_txns;
END;
$$ LANGUAGE plpgsql;

-- Stored Function 2: Upsert monthly budget
CREATE OR REPLACE FUNCTION sp_set_or_update_budget(
    p_user_id BIGINT,
    p_category_id BIGINT,
    p_month_start DATE,
    p_budget_amount NUMERIC(12,2)
)
RETURNS VOID AS $$
BEGIN
    INSERT INTO budgets (user_id, category_id, month_start_date, budget_amount)
    VALUES (p_user_id, p_category_id, p_month_start, p_budget_amount)
    ON CONFLICT (user_id, category_id, month_start_date)
    DO UPDATE SET budget_amount = EXCLUDED.budget_amount;
END;
$$ LANGUAGE plpgsql;

-- Run once to initialize spent_amount values from existing transactions
UPDATE budgets b
SET spent_amount = COALESCE((
    SELECT SUM(t.amount)
    FROM transactions t
    WHERE t.user_id = b.user_id
      AND t.category_id = b.category_id
      AND t.transaction_type = 'EXPENSE'
      AND date_trunc('month', t.transaction_date)::date = b.month_start_date
), 0);
