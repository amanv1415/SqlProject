# Backend Integration Plan (Node.js or Python)

## Option A: Node.js (Express + PostgreSQL)

Tech stack:
- Express.js
- pg (PostgreSQL driver)
- zod or joi for request validation
- JWT auth

Suggested API routes:

- POST /api/auth/register
- POST /api/auth/login

- GET /api/categories
- POST /api/categories
- PUT /api/categories/:categoryId
- DELETE /api/categories/:categoryId

- GET /api/transactions?month=2026-04&type=EXPENSE
- POST /api/transactions
- PUT /api/transactions/:transactionId
- DELETE /api/transactions/:transactionId

- GET /api/budgets?month=2026-04
- POST /api/budgets
- PUT /api/budgets/:budgetId

- GET /api/reports/monthly-summary?month=2026-04
- GET /api/reports/category-wise?month=2026-04
- GET /api/reports/top-expenses?limit=10
- GET /api/reports/budget-vs-actual?month=2026-04

Service layering:
- controller: validates request, handles HTTP status
- service: business rules (e.g., owner-based access)
- repository: raw SQL query execution

## Option B: Python (FastAPI + PostgreSQL)

Tech stack:
- FastAPI
- psycopg or asyncpg
- pydantic
- alembic for migrations

Same endpoint design as Node.js, but use:
- dependency injection for DB session
- pydantic schemas for DTOs
- async routes for read-heavy endpoints

## Security and Production Basics

- Use environment variables: DB_URL, JWT_SECRET
- Add index-aware pagination for list APIs
- Restrict each query by user_id from JWT
- Add basic rate limiting for auth endpoints
- Add tests for report endpoints and trigger behavior
