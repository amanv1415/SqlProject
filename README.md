# Smart Expense Tracker (SQL Project)

A practical, resume-ready SQL project that models personal finance management with realistic budgeting and reporting workflows.

## Why this project is strong

- Real-world domain: personal finance, spending analysis, budgeting, alerts
- Proper relational design with normalization and constraints
- Advanced SQL usage: triggers, stored functions, window functions, subqueries
- Analytics-focused queries suitable for dashboards and backend APIs

## Tech Stack

- PostgreSQL (recommended: v14+)
- Optional backend: Node.js (Express) or Python (FastAPI)

## Project Structure

```
Smart Expense Tracker/
  database/
    schema.sql
    sample_data.sql
    advanced_features.sql
    crud_operations.sql
    reports.sql
    analytics.sql
  docs/
    api-structure.md
    frontend-ideas.md
  README.md
```

## ER Diagram (Text Explanation)

Entities and relationships:

- users (1) -> (many) categories
  Each user owns personal categories (Food, Rent, Salary, etc.).

- users (1) -> (many) transactions
  Each transaction belongs to exactly one user.

- categories (1) -> (many) transactions
  Every transaction is tagged to one category.

- users (1) -> (many) budgets
  Budget rows are maintained per user, category, and month.

- categories (1) -> (many) budgets
  A budget category (e.g., Food) can repeat monthly.

- budgets (1) -> (many) budget_alerts
  Alerts are logged when spending exceeds budget.

Normalization approach:
- 1NF: atomic columns, no repeating groups.
- 2NF: non-key attributes depend on full PK.
- 3NF: category metadata and user metadata are separated from transactions.

## Setup and Run

1. Create a PostgreSQL database, for example `smart_expense_tracker`.
2. Run scripts in this order:

```sql
\i database/schema.sql
\i database/sample_data.sql
\i database/advanced_features.sql
\i database/crud_operations.sql
\i database/reports.sql
\i database/analytics.sql
```

If you are using pgAdmin or DBeaver, execute files in the same order.

## Key Features Implemented

- User-specific categories and transactions
- Monthly budgets by category
- Budget tracking with automatic spent updates via trigger
- Budget exceeded alerts via trigger + alerts table
- Monthly summary stored function:

```sql
SELECT * FROM sp_get_monthly_summary(1, 2026, 4);
```

- Budget upsert stored function:

```sql
SELECT sp_set_or_update_budget(1, 1, '2026-05-01', 700.00);
```

## Core Reports Included

- Monthly spending
- Category-wise spending
- Top expenses
- Savings calculation
- Highest spending category
- Monthly trends with MoM change
- Average expense per user
- Budget vs actual comparison

## Resume Bullet Points (ATS-Friendly)

- Designed and implemented a normalized PostgreSQL schema for a Smart Expense Tracker with 6 relational tables, foreign keys, check constraints, and indexed reporting paths.
- Built advanced SQL automation using PL/pgSQL triggers and stored functions to maintain real-time budget utilization and generate over-budget alerts.
- Developed analytics queries using joins, CTEs, subqueries, GROUP BY, and window functions (ROW_NUMBER, LAG) to power monthly and category-level financial insights.
- Documented backend-ready API design and dashboard reporting requirements to support end-to-end integration with Node.js (Express) or Python (FastAPI).

## Ideas to Make It Stand Out Further

- Add recurring transaction scheduler (monthly rent/subscriptions)
- Add multi-currency support with FX conversion table
- Add goal-based savings module (vacation, emergency fund)
- Add row-level security (RLS) for production-grade isolation
- Add CI pipeline to run SQL migration and query tests automatically
