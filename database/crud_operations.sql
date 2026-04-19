-- Smart Expense Tracker - CRUD Operations

-- CREATE: add a new category for user 1
INSERT INTO categories (user_id, category_name, category_type, is_system_default)
VALUES (1, 'Gym', 'EXPENSE', FALSE);

-- CREATE: add a new expense transaction
INSERT INTO transactions (
    user_id, category_id, transaction_date, amount,
    transaction_type, payment_method, merchant, notes
)
VALUES (
    1, 1, '2026-04-20', 38.50,
    'EXPENSE', 'CARD', 'Fresh Basket', 'Vegetables and fruits'
);

-- READ: all transactions of a user in descending date order
SELECT
    t.transaction_id,
    t.transaction_date,
    c.category_name,
    t.transaction_type,
    t.amount,
    t.payment_method,
    t.merchant,
    t.notes
FROM transactions t
JOIN categories c ON c.category_id = t.category_id
WHERE t.user_id = 1
ORDER BY t.transaction_date DESC, t.transaction_id DESC;

-- UPDATE: fix a transaction amount and note
UPDATE transactions
SET amount = 40.00,
    notes = 'Corrected amount after bill split'
WHERE transaction_id = 1;

-- DELETE: remove an accidental transaction
DELETE FROM transactions
WHERE transaction_id = 1;
