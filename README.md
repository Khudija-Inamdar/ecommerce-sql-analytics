# E-Commerce Sales & Customer Analytics

E-Commerce Sales & Customer Analytics using SQLite & Python — a 5-table relational database with 15 business queries covering JOINs, CTEs, Window Functions, Cohort Analysis, and Subqueries.

## Overview

This project models a small e-commerce operation: customers place orders, orders contain line items (order_items) for products, and each order has an associated payment. The accompanying Python runner (`run.py`) rebuilds a fresh SQLite database from `schema.sql` + `seed_data.sql` (~120 records across 5 tables), executes all 15 analytical queries, and prints formatted results.

Designed as a portfolio-ready SQL demonstration: every query targets a concrete business question (customer lifetime value, monthly revenue trends, product-category performance, churn risk, payment success rates, customer cohorts, etc.) and uses a distinct SQL technique.

## Tech Stack

| Layer | Technology |
|-------|------------|
| Database | SQLite (serverless, file-based) |
| Language | Python 3 (`sqlite3` standard library) |
| Schema / Seed | `schema.sql`, `seed_data.sql` |
| Queries | `queries.sql` (15 business queries) |
| Runner | `run.py` |

## Key SQL Concepts Demonstrated

- **JOINs** — inner joins across Customers, Orders, Order_Items, Products, Payments
- **GROUP BY / HAVING** — aggregations with group-level filtering
- **Subqueries** — `NOT IN`, correlated subqueries, `NOT EXISTS`
- **CTEs** — Common Table Expressions for multi-step analytics
- **Window Functions** — `RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`, `SUM(...) OVER (...)`
- **Conditional Aggregation** — `SUM(CASE ...)` for payment success rates
- **Cohort Analysis** — first-purchase month grouping + repeat-purchase rate
- **Date Math** — `strftime`, `date(...)`, `'-60 days'` for churn windows

## Entity Relationship Diagram

### Mermaid

```mermaid
erDiagram
    Customers ||--o{ Orders : places
    Customers {
        int customer_id PK
        string first_name
        string last_name
        string email UK
        string phone
        string city
        string state
        string country
        string customer_segment
        date created_at
    }
    Orders ||--|{ Order_Items : contains
    Orders ||--|| Payments : has
    Orders {
        int order_id PK
        int customer_id FK
        date order_date
        string status
        string shipping_address
        real total_amount
    }
    Order_Items {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        real unit_price
        real discount
    }
    Products ||--|{ Order_Items : included_in
    Products {
        int product_id PK
        string product_name
        string category
        real price
        real cost
        int stock_quantity
        date created_at
    }
    Payments {
        int payment_id PK
        int order_id FK UK
        date payment_date
        real amount
        string payment_method
        string payment_status
    }
```

### ASCII ER Diagram

```
CUSTOMERS                         ORDERS
-------------                     -------
customer_id PK  1                 order_id PK  1
first_name                          customer_id FK  M
last_name                           order_date
email UK                            status
phone                               shipping_address
city                                total_amount
state
country
customer_segment
created_at
    | 1
    | places
    | M
    v
ORDERS                              PAYMENTS
-------                             --------
order_id PK  1                      payment_id PK
customer_id FK   M                  order_id FK UK  1
order_date                          payment_date
status                              amount
shipping_address                    payment_method
total_amount                        payment_status
    | 1                             ^
    | contains                      | has
    | M                             | 1
    v                               |
ORDER_ITEMS                         |
------------                        |
order_item_id PK                    |
order_id FK   M                     |
product_id FK   M                   |
quantity                            |
unit_price                          |
discount                            ^
                                    |
PRODUCTS                            |
------------                        |
product_id PK                       |
product_name                        |
category                            |
price                               |
cost                                |
stock_quantity                      |
created_at                          ^
                                    |
                                    |
order_ITEMS -----> contains -----> PRODUCTS (1:M via product_id)
```

### Table Relationships

| Child Table | Parent(s) | Foreign Key(s) |
|-------------|-----------|----------------|
| Orders | Customers | `customer_id` → `Customers(customer_id)` |
| Order_Items | Orders | `order_id` → `Orders(order_id)` |
| Order_Items | Products | `product_id` → `Products(product_id)` |
| Payments | Orders | `order_id` → `Orders(order_id)` (UNIQUE — one payment per order) |

## Sample Query Outputs

All outputs below are real results from `python run.py` against the seeded data.

### Q1 — Total revenue by customer segment (JOIN + GROUP BY)

```
  customer_segment | order_count | total_revenue
  -----------------+-------------+--------------
  Gold             | 7           | 2254.93
  Silver           | 8           | 1204.97
  Platinum         | 5           | 1199.94
  Bronze           | 5           | 525.0
```

### Q2 — Top 5 customers by lifetime spend (JOIN + GROUP BY + LIMIT)

```
  customer_id | customer_name   | customer_segment | order_count | lifetime_spend
  ------------+-----------------+------------------+-------------+---------------
  1           | John Doe        | Gold             | 3           | 1454.97
  4           | Emily Davis     | Platinum         | 3           | 629.96
  10          | Patricia Taylor | Gold             | 2           | 579.96
  8           | Lisa Anderson   | Platinum         | 2           | 569.98
  2           | Jane Smith      | Silver           | 3           | 509.98
```

### Q8 — Revenue per product with rank (Window Function: RANK)

```
  product_id | product_name        | category          | product_revenue | revenue_rank
  -----------+---------------------+-------------------+-----------------+-------------
  1          | Laptop Pro 15"      | Electronics       | 5199.96         | 1
  5          | Running Shoes       | Footwear          | 720.0           | 2
  3          | Mechanical Keyboard | Electronics       | 449.95          | 3
  2          | Wireless Mouse      | Electronics       | 299.9           | 4
  7          | Cotton T-Shirt      | Clothing          | 250.0           | 5
```

### Q15 — Customer cohort by first-purchase month (CTE + Window Function)

```
  cohort_month | customer_count | repeat_customers | repeat_rate_pct
  -------------+----------------+------------------+----------------
  2024-01      | 3              | 3                | 100.0
  2024-02      | 3              | 3                | 100.0
  2024-03      | 3              | 3                | 100.0
  2024-06      | 1              | 0                | 0.0
```

### All 15 Business Queries

| # | Query | SQL Concept | Business Question |
|---|-------|-------------|-------------------|
| 1 | Total revenue by customer segment | JOIN + GROUP BY | How much has each customer segment spent? |
| 2 | Top 5 customers by lifetime spend | JOIN + GROUP BY + LIMIT | Who are the most valuable VIP customers? |
| 3 | Monthly revenue trend | GROUP BY + strftime | How does revenue trend month over month? |
| 4 | Product category performance | JOIN + GROUP BY + HAVING | Which categories exceed $500 in sales? |
| 5 | Customers who bought >1 category | JOIN + GROUP BY + HAVING + COUNT DISTINCT | Who are cross-category upsell candidates? |
| 6 | Orders with no completed payment | Subquery + NOT IN | Which orders need payment follow-up? |
| 7 | Customer AOV vs store average | Correlated Subquery | How does each customer's AOV compare to store average? |
| 8 | Revenue per product with rank | Window Function: RANK | Which products are the best sellers? |
| 9 | Running total of monthly revenue | Window Function: SUM OVER | What is cumulative revenue pacing? |
| 10 | Each customer's most recent order | Window Function: ROW_NUMBER + CTE | What was each customer's latest order? |
| 11 | Payment success rate by method | JOIN + GROUP BY + conditional aggregation | Which payment methods are most reliable? |
| 12 | Customers with no orders in last 60 days | Subquery + NOT EXISTS | Which customers may have churned? |
| 13 | Order value breakdown with discount impact | CTE + arithmetic | What is gross vs net revenue per order? |
| 14 | Top 3 products per category by units sold | Window Function: DENSE_RANK + CTE | Which products lead within each category? |
| 15 | Customer cohort by first-purchase month | CTE + Window Function | How does retention vary by cohort month? |

## How to Run Locally

### Prerequisites

- Python 3 (includes `sqlite3` in the standard library — no external packages needed)

### Steps

```bash
# 1. Clone or navigate to the project folder
cd D:\sql-project

# 2. Run the builder/query runner
python run.py
```

`run.py` will:
1. Delete any existing `database.db` for a clean rebuild.
2. Create all tables from `schema.sql`.
3. Load ~120 seed records from `seed_data.sql`.
4. Execute all 15 queries from `queries.sql` and print formatted ASCII tables.

### Files

| File | Purpose |
|------|---------|
| `schema.sql` | Table definitions with PKs, FKs, CHECK constraints |
| `seed_data.sql` | ~120 records across Customers, Products, Orders, Order_Items, Payments |
| `queries.sql` | 15 analytical business queries |
| `run.py` | Python runner that rebuilds the DB and prints all query results |
| `database.db` | Generated SQLite database (created by `run.py`, git-ignored) |

## License

MIT — feel free to use as a template or learning reference.