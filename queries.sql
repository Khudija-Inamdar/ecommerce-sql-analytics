-- ============================================================
-- E-Commerce Sales & Customer Analytics — Business Queries
-- Covers: JOINs, GROUP BY, HAVING, Subqueries, CTEs, Window Functions
-- Run each statement individually; results are printed by run.py
-- ============================================================

-- Q1: Total revenue by customer segment (JOIN + GROUP BY)
-- Shows how much each customer segment has spent overall.
SELECT
    c.customer_segment,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(SUM(o.total_amount), 2) AS total_revenue
FROM Customers c
JOIN Orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_segment
ORDER BY total_revenue DESC;

-- Q2: Top 5 customers by lifetime spend (JOIN + GROUP BY + ORDER BY + LIMIT)
-- Identifies the most valuable customers for VIP treatment.
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.customer_segment,
    COUNT(o.order_id) AS order_count,
    ROUND(SUM(o.total_amount), 2) AS lifetime_spend
FROM Customers c
JOIN Orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.customer_segment
ORDER BY lifetime_spend DESC
LIMIT 5;

-- Q3: Monthly revenue trend (GROUP BY + strftime)
-- Aggregates revenue by month to spot growth patterns.
SELECT
    strftime('%Y-%m', o.order_date) AS order_month,
    COUNT(o.order_id) AS order_count,
    ROUND(SUM(o.total_amount), 2) AS monthly_revenue
FROM Orders o
WHERE o.status != 'Cancelled'
GROUP BY order_month
ORDER BY order_month;

-- Q4: Product category performance (JOIN + GROUP BY + HAVING)
-- Categories with total sales above $500; filters groups with HAVING.
SELECT
    p.category,
    COUNT(oi.order_item_id) AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS category_revenue
FROM Products p
JOIN Order_Items oi ON oi.product_id = p.product_id
GROUP BY p.category
HAVING category_revenue > 500
ORDER BY category_revenue DESC;

-- Q5: Customers who bought from more than one category (JOIN + GROUP BY + HAVING + COUNT DISTINCT)
-- Cross-category shoppers are good upsell candidates.
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(DISTINCT p.category) AS categories_bought
FROM Customers c
JOIN Orders o ON o.customer_id = c.customer_id
JOIN Order_Items oi ON oi.order_id = o.order_id
JOIN Products p ON p.product_id = oi.product_id
WHERE o.status != 'Cancelled'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING categories_bought > 1
ORDER BY categories_bought DESC;

-- Q6: Orders with no completed payment (Subquery + NOT IN)
-- Flags orders that may need follow-up for payment collection.
SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.status,
    o.total_amount
FROM Orders o
WHERE o.order_id NOT IN (
    SELECT p.order_id FROM Payments p WHERE p.payment_status = 'Completed'
)
ORDER BY o.order_date;

-- Q7: Average order value per customer vs. overall average (Correlated Subquery)
-- Compares each customer's AOV to the store-wide AOV.
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    ROUND(AVG(o.total_amount), 2) AS customer_aov,
    (SELECT ROUND(AVG(total_amount), 2) FROM Orders WHERE status != 'Cancelled') AS store_avg_aov,
    CASE
        WHEN AVG(o.total_amount) > (SELECT AVG(total_amount) FROM Orders WHERE status != 'Cancelled')
        THEN 'Above Average'
        ELSE 'Below Average'
    END AS aov_tier
FROM Customers c
JOIN Orders o ON o.customer_id = c.customer_id
WHERE o.status != 'Cancelled'
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY customer_aov DESC;

-- Q8: Revenue per product with rank (Window Function: RANK)
-- Ranks products by revenue; useful for identifying best-sellers.
SELECT
    p.product_id,
    p.product_name,
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS product_revenue,
    RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) DESC) AS revenue_rank
FROM Products p
JOIN Order_Items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY revenue_rank;

-- Q9: Running total of monthly revenue (Window Function: SUM OVER)
-- Cumulative revenue over time to track pacing against targets.
WITH monthly AS (
    SELECT
        strftime('%Y-%m', order_date) AS order_month,
        ROUND(SUM(total_amount), 2) AS month_revenue
    FROM Orders
    WHERE status != 'Cancelled'
    GROUP BY order_month
)
SELECT
    order_month,
    month_revenue,
    ROUND(SUM(month_revenue) OVER (ORDER BY order_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS running_total_revenue
FROM monthly
ORDER BY order_month;

-- Q10: Each customer's most recent order (Window Function: ROW_NUMBER + CTE)
-- Finds the latest order per customer using a ranking window.
WITH ranked_orders AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.order_date,
        o.status,
        o.total_amount,
        ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date DESC) AS rn
    FROM Orders o
)
SELECT
    ro.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    ro.order_id,
    ro.order_date AS last_order_date,
    ro.status,
    ro.total_amount
FROM ranked_orders ro
JOIN Customers c ON c.customer_id = ro.customer_id
WHERE ro.rn = 1
ORDER BY ro.customer_id;

-- Q11: Payment success rate by method (JOIN + GROUP BY + conditional aggregation)
-- Evaluates which payment methods are most reliable.
SELECT
    p.payment_method,
    COUNT(*) AS total_payments,
    SUM(CASE WHEN p.payment_status = 'Completed' THEN 1 ELSE 0 END) AS completed_count,
    ROUND(100.0 * SUM(CASE WHEN p.payment_status = 'Completed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS success_rate_pct
FROM Payments p
GROUP BY p.payment_method
ORDER BY success_rate_pct DESC;

-- Q12: Customers with no orders in the last 60 days (Subquery + NOT EXISTS)
-- Identifies potentially churned customers for re-engagement.
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.customer_segment,
    c.created_at
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM Orders o
    WHERE o.customer_id = c.customer_id
      AND o.order_date > date((SELECT MAX(order_date) FROM Orders), '-60 days')
)
ORDER BY c.customer_segment, c.customer_id;

-- Q13: Order value breakdown with discount impact (CTE + arithmetic)
-- Shows gross vs. net revenue per order including discounts applied.
WITH order_detail AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.order_date,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS gross_amount,
        ROUND(SUM(oi.quantity * oi.unit_price * oi.discount), 2) AS discount_amount,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_amount
    FROM Orders o
    JOIN Order_Items oi ON oi.order_id = o.order_id
    WHERE o.status != 'Cancelled'
    GROUP BY o.order_id, o.customer_id, o.order_date
)
SELECT
    order_id,
    customer_id,
    order_date,
    gross_amount,
    discount_amount,
    net_amount,
    ROUND(100.0 * discount_amount / gross_amount, 1) AS discount_pct
FROM order_detail
ORDER BY net_amount DESC;

-- Q14: Top 3 products per category by units sold (Window Function: DENSE_RANK + CTE)
-- Finds best-selling products within each category for inventory planning.
WITH category_sales AS (
    SELECT
        p.category,
        p.product_id,
        p.product_name,
        SUM(oi.quantity) AS units_sold,
        DENSE_RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity) DESC) AS cat_rank
    FROM Products p
    JOIN Order_Items oi ON oi.product_id = p.product_id
    GROUP BY p.category, p.product_id, p.product_name
)
SELECT
    category,
    product_id,
    product_name,
    units_sold
FROM category_sales
WHERE cat_rank <= 3
ORDER BY category, cat_rank, units_sold DESC;

-- Q15: Customer cohort by first-purchase month + repeat purchase rate (CTE + Window Function)
-- Groups customers by the month of their first order and measures retention.
WITH first_orders AS (
    SELECT
        customer_id,
        MIN(order_date) AS first_order_date
    FROM Orders
    WHERE status != 'Cancelled'
    GROUP BY customer_id
),
customer_cohort AS (
    SELECT
        fo.customer_id,
        strftime('%Y-%m', fo.first_order_date) AS cohort_month,
        COUNT(o.order_id) AS total_orders
    FROM first_orders fo
    LEFT JOIN Orders o ON o.customer_id = fo.customer_id AND o.status != 'Cancelled'
    GROUP BY fo.customer_id, cohort_month
)
SELECT
    cohort_month,
    COUNT(DISTINCT customer_id) AS customer_count,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) / COUNT(DISTINCT customer_id), 1) AS repeat_rate_pct
FROM customer_cohort
GROUP BY cohort_month
ORDER BY cohort_month;
