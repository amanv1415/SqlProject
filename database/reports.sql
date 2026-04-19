-- Smart Expense Tracker - Reporting Queries

-- 1) Monthly spending (expense only) per user
SELECT
    t.user_id,
    DATE_TRUNC('month', t.transaction_date)::date AS month_start,
    SUM(t.amount)::NUMERIC(12,2) AS total_spent
FROM transactions t
WHERE t.transaction_type = 'EXPENSE'
GROUP BY t.user_id, DATE_TRUNC('month', t.transaction_date)
ORDER BY t.user_id, month_start;

-- 2) Category-wise spending for a specific user and month
SELECT
    c.category_name,
    SUM(t.amount)::NUMERIC(12,2) AS category_spend
FROM transactions t
JOIN categories c ON c.category_id = t.category_id
WHERE t.user_id = 1
  AND t.transaction_type = 'EXPENSE'
  AND DATE_TRUNC('month', t.transaction_date)::date = '2026-04-01'
GROUP BY c.category_name
ORDER BY category_spend DESC;

-- 3) Top expenses (overall, top 10)
SELECT
    t.transaction_id,
    u.full_name,
    c.category_name,
    t.transaction_date,
    t.amount,
    t.merchant
FROM transactions t
JOIN users u ON u.user_id = t.user_id
JOIN categories c ON c.category_id = t.category_id
WHERE t.transaction_type = 'EXPENSE'
ORDER BY t.amount DESC
LIMIT 10;

-- 4) Savings calculation per user per month
SELECT
    user_id,
    month_start,
    total_income,
    total_expense,
    (total_income - total_expense)::NUMERIC(12,2) AS savings
FROM (
    SELECT
        t.user_id,
        DATE_TRUNC('month', t.transaction_date)::date AS month_start,
        COALESCE(SUM(CASE WHEN t.transaction_type = 'INCOME' THEN t.amount END), 0)::NUMERIC(12,2) AS total_income,
        COALESCE(SUM(CASE WHEN t.transaction_type = 'EXPENSE' THEN t.amount END), 0)::NUMERIC(12,2) AS total_expense
    FROM transactions t
    GROUP BY t.user_id, DATE_TRUNC('month', t.transaction_date)
) s
ORDER BY user_id, month_start;
