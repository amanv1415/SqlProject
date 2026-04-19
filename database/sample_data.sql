-- Smart Expense Tracker - Sample Data
-- Run after schema.sql

INSERT INTO users (full_name, email, password_hash, currency_code, monthly_income)
VALUES
('Aman Verma', 'aman.verma@email.com', 'hashed_pw_aman', 'USD', 4500.00),
('Riya Sharma', 'riya.sharma@email.com', 'hashed_pw_riya', 'USD', 5200.00),
('Karan Mehta', 'karan.mehta@email.com', 'hashed_pw_karan', 'USD', 3800.00);

-- Categories for user 1
INSERT INTO categories (user_id, category_name, category_type, is_system_default)
VALUES
(1, 'Food', 'EXPENSE', TRUE),
(1, 'Rent', 'EXPENSE', TRUE),
(1, 'Transport', 'EXPENSE', TRUE),
(1, 'Utilities', 'EXPENSE', TRUE),
(1, 'Entertainment', 'EXPENSE', TRUE),
(1, 'Healthcare', 'EXPENSE', TRUE),
(1, 'Salary', 'INCOME', TRUE),
(1, 'Freelance', 'INCOME', FALSE);

-- Categories for user 2
INSERT INTO categories (user_id, category_name, category_type, is_system_default)
VALUES
(2, 'Food', 'EXPENSE', TRUE),
(2, 'Rent', 'EXPENSE', TRUE),
(2, 'Travel', 'EXPENSE', FALSE),
(2, 'Salary', 'INCOME', TRUE);

-- Categories for user 3
INSERT INTO categories (user_id, category_name, category_type, is_system_default)
VALUES
(3, 'Food', 'EXPENSE', TRUE),
(3, 'Rent', 'EXPENSE', TRUE),
(3, 'Investments', 'EXPENSE', FALSE),
(3, 'Salary', 'INCOME', TRUE);

INSERT INTO budgets (user_id, category_id, month_start_date, budget_amount)
VALUES
(1, 1, '2026-03-01', 600.00),
(1, 2, '2026-03-01', 1400.00),
(1, 3, '2026-03-01', 250.00),
(1, 5, '2026-03-01', 300.00),
(1, 1, '2026-04-01', 650.00),
(1, 2, '2026-04-01', 1400.00),
(1, 3, '2026-04-01', 280.00),
(1, 5, '2026-04-01', 320.00),
(2, 9, '2026-04-01', 700.00),
(2, 10, '2026-04-01', 1500.00),
(3, 13, '2026-04-01', 500.00),
(3, 14, '2026-04-01', 1200.00);

-- User 1 transactions (March + April)
INSERT INTO transactions (user_id, category_id, transaction_date, amount, transaction_type, payment_method, merchant, notes)
VALUES
(1, 7, '2026-03-01', 4500.00, 'INCOME', 'BANK_TRANSFER', 'Tech Corp', 'Monthly salary'),
(1, 2, '2026-03-03', 1400.00, 'EXPENSE', 'BANK_TRANSFER', 'Green Residency', 'March rent'),
(1, 1, '2026-03-04', 56.20, 'EXPENSE', 'CARD', 'Whole Foods', 'Groceries'),
(1, 3, '2026-03-05', 18.00, 'EXPENSE', 'UPI', 'Metro Card', 'Commute'),
(1, 5, '2026-03-06', 42.50, 'EXPENSE', 'CARD', 'Netflix', 'Subscription'),
(1, 4, '2026-03-08', 85.00, 'EXPENSE', 'CARD', 'City Power', 'Electricity bill'),
(1, 1, '2026-03-11', 23.40, 'EXPENSE', 'UPI', 'Star Coffee', 'Snacks'),
(1, 8, '2026-03-13', 600.00, 'INCOME', 'BANK_TRANSFER', 'Client A', 'Landing page project'),
(1, 6, '2026-03-15', 95.00, 'EXPENSE', 'CARD', 'MediCare', 'Pharmacy'),
(1, 1, '2026-04-02', 62.10, 'EXPENSE', 'CARD', 'Trader Joe''s', 'Groceries'),
(1, 2, '2026-04-03', 1400.00, 'EXPENSE', 'BANK_TRANSFER', 'Green Residency', 'April rent'),
(1, 3, '2026-04-04', 21.00, 'EXPENSE', 'UPI', 'City Cabs', 'Office commute'),
(1, 5, '2026-04-05', 120.00, 'EXPENSE', 'CARD', 'Cineplex', 'Movie night'),
(1, 1, '2026-04-12', 44.00, 'EXPENSE', 'UPI', 'Fresh Basket', 'Groceries'),
(1, 8, '2026-04-16', 450.00, 'INCOME', 'BANK_TRANSFER', 'Client B', 'API integration'),
(1, 4, '2026-04-18', 92.00, 'EXPENSE', 'CARD', 'City Power', 'Electricity bill');

-- User 2 transactions
INSERT INTO transactions (user_id, category_id, transaction_date, amount, transaction_type, payment_method, merchant, notes)
VALUES
(2, 12, '2026-04-01', 5200.00, 'INCOME', 'BANK_TRANSFER', 'Data Systems', 'Monthly salary'),
(2, 10, '2026-04-02', 1500.00, 'EXPENSE', 'BANK_TRANSFER', 'Urban Heights', 'April rent'),
(2, 9, '2026-04-05', 79.00, 'EXPENSE', 'CARD', 'Market Plus', 'Groceries'),
(2, 11, '2026-04-12', 300.00, 'EXPENSE', 'CARD', 'AirFly', 'Weekend travel');

-- User 3 transactions
INSERT INTO transactions (user_id, category_id, transaction_date, amount, transaction_type, payment_method, merchant, notes)
VALUES
(3, 16, '2026-04-01', 3800.00, 'INCOME', 'BANK_TRANSFER', 'Bright Labs', 'Monthly salary'),
(3, 14, '2026-04-02', 1200.00, 'EXPENSE', 'BANK_TRANSFER', 'Sun Apartments', 'April rent'),
(3, 13, '2026-04-03', 65.00, 'EXPENSE', 'CARD', 'QuickMart', 'Groceries'),
(3, 15, '2026-04-10', 500.00, 'EXPENSE', 'BANK_TRANSFER', 'Index Fund', 'Monthly SIP');
