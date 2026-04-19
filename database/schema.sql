-- Smart Expense Tracker - Database Schema (PostgreSQL)
-- Run this file first.

DROP TABLE IF EXISTS budget_alerts CASCADE;
DROP TABLE IF EXISTS transactions CASCADE;
DROP TABLE IF EXISTS budgets CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    user_id          BIGSERIAL PRIMARY KEY,
    full_name        VARCHAR(100) NOT NULL,
    email            VARCHAR(150) NOT NULL UNIQUE,
    password_hash    VARCHAR(255) NOT NULL,
    currency_code    CHAR(3) NOT NULL DEFAULT 'USD',
    monthly_income   NUMERIC(12,2) NOT NULL CHECK (monthly_income >= 0),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
    category_id        BIGSERIAL PRIMARY KEY,
    user_id            BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    category_name      VARCHAR(50) NOT NULL,
    category_type      VARCHAR(10) NOT NULL CHECK (category_type IN ('EXPENSE', 'INCOME')),
    is_system_default  BOOLEAN NOT NULL DEFAULT FALSE,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_category_name_per_user UNIQUE (user_id, category_name),
    CONSTRAINT uq_categories_user_category_id UNIQUE (user_id, category_id)
);

CREATE TABLE budgets (
    budget_id         BIGSERIAL PRIMARY KEY,
    user_id           BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    category_id       BIGINT NOT NULL REFERENCES categories(category_id) ON DELETE CASCADE,
    month_start_date  DATE NOT NULL,
    budget_amount     NUMERIC(12,2) NOT NULL CHECK (budget_amount >= 0),
    spent_amount      NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (spent_amount >= 0),
    created_at        TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_budget_user_category_month UNIQUE (user_id, category_id, month_start_date)
);

CREATE TABLE transactions (
    transaction_id      BIGSERIAL PRIMARY KEY,
    user_id             BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    category_id         BIGINT NOT NULL REFERENCES categories(category_id) ON DELETE RESTRICT,
    transaction_date    DATE NOT NULL,
    amount              NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    transaction_type    VARCHAR(10) NOT NULL CHECK (transaction_type IN ('EXPENSE', 'INCOME')),
    payment_method      VARCHAR(20) NOT NULL CHECK (payment_method IN ('CASH', 'CARD', 'UPI', 'BANK_TRANSFER', 'WALLET')),
    merchant            VARCHAR(120),
    notes               VARCHAR(255),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_transaction_category_user_match FOREIGN KEY (user_id, category_id)
        REFERENCES categories(user_id, category_id)
        DEFERRABLE INITIALLY IMMEDIATE
);

CREATE TABLE budget_alerts (
    alert_id            BIGSERIAL PRIMARY KEY,
    budget_id           BIGINT NOT NULL REFERENCES budgets(budget_id) ON DELETE CASCADE,
    user_id             BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    category_id         BIGINT NOT NULL REFERENCES categories(category_id) ON DELETE CASCADE,
    month_start_date    DATE NOT NULL,
    spent_amount        NUMERIC(12,2) NOT NULL,
    budget_amount       NUMERIC(12,2) NOT NULL,
    alert_message       VARCHAR(255) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_transactions_user_date ON transactions (user_id, transaction_date);
CREATE INDEX idx_transactions_category_date ON transactions (category_id, transaction_date);
CREATE INDEX idx_budgets_user_month ON budgets (user_id, month_start_date);

-- Auto-update users.updated_at on change
CREATE OR REPLACE FUNCTION fn_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_set_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION fn_set_updated_at();
