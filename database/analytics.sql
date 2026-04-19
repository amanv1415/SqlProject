-- Smart Expense Tracker - Analytics Queries

-- 1) Highest spending category per user (window function)
WITH category_spend AS (
    SELECT
        t.user_id,
        c.category_name,
        SUM(t.amount) AS total_spend
    FROM transactions t
    JOIN categories c ON c.category_id = t.category_id
    WHERE t.transaction_type = 'EXPENSE'
    GROUP BY t.user_id, c.category_name
), ranked AS (
    SELECT
        user_id,
        category_name,
        total_spend,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY total_spend DESC) AS rn
    FROM category_spend
)
SELECT user_id, category_name, total_spend::NUMERIC(12,2)
FROM ranked
WHERE rn = 1;

-- 2) Monthly spending trend with previous month comparison (LAG)
WITH monthly_expense AS (
    SELECT
        user_id,
        DATE_TRUNC('month', transaction_date)::date AS month_start,
        SUM(amount) AS monthly_spend
    FROM transactions
    WHERE transaction_type = 'EXPENSE'
    GROUP BY user_id, DATE_TRUNC('month', transaction_date)
)
SELECT
    user_id,
    month_start,
    monthly_spend::NUMERIC(12,2) AS monthly_spend,
    LAG(monthly_spend) OVER (PARTITION BY user_id ORDER BY month_start)::NUMERIC(12,2) AS prev_month_spend,
    (monthly_spend - COALESCE(LAG(monthly_spend) OVER (PARTITION BY user_id ORDER BY month_start), 0))::NUMERIC(12,2) AS month_over_month_change
FROM monthly_expense
ORDER BY user_id, month_start;

-- 3) Average expense amount per user (subquery)
SELECT
    u.user_id,
    u.full_name,
    (
        SELECT AVG(t.amount)
        FROM transactions t
        WHERE t.user_id = u.user_id
          AND t.transaction_type = 'EXPENSE'
    )::NUMERIC(12,2) AS avg_expense_amount
FROM users u
ORDER BY u.user_id;

-- 4) Budget vs actual comparison by month/category
SELECT
    b.user_id,
    b.month_start_date,
    c.category_name,
    b.budget_amount::NUMERIC(12,2) AS budget_amount,
    b.spent_amount::NUMERIC(12,2) AS actual_spent,
    (b.budget_amount - b.spent_amount)::NUMERIC(12,2) AS variance,
    CASE
        WHEN b.spent_amount > b.budget_amount THEN 'OVER_BUDGET'
        WHEN b.spent_amount = b.budget_amount THEN 'ON_TARGET'
        ELSE 'UNDER_BUDGET'
    END AS budget_status
FROM budgets b
JOIN categories c ON c.category_id = b.category_id
ORDER BY b.user_id, b.month_start_date, c.category_name;
