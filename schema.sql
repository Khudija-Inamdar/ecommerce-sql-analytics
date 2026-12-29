-- ============================================================
-- E-Commerce Sales & Customer Analytics
-- SQLite Schema
-- Tables: Customers, Products, Orders, Order_Items, Payments
-- ============================================================

-- Drop tables in reverse dependency order (children first)
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Order_Items;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Customers;

-- Customers: one row per registered shopper
CREATE TABLE Customers (
    customer_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name      TEXT NOT NULL,
    last_name       TEXT NOT NULL,
    email           TEXT NOT NULL UNIQUE,
    phone           TEXT,
    city            TEXT NOT NULL,
    state           TEXT NOT NULL,
    country         TEXT NOT NULL,
    customer_segment TEXT NOT NULL
        CHECK (customer_segment IN ('Bronze', 'Silver', 'Gold', 'Platinum')),
    created_at      TEXT NOT NULL          -- ISO-8601 date (YYYY-MM-DD)
);

-- Products: one row per sellable item
CREATE TABLE Products (
    product_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    product_name    TEXT NOT NULL,
    category        TEXT NOT NULL,
    price           REAL NOT NULL CHECK (price > 0),
    cost            REAL NOT NULL CHECK (cost > 0),
    stock_quantity  INTEGER NOT NULL CHECK (stock_quantity >= 0),
    created_at      TEXT NOT NULL
);

-- Orders: one row per customer order
CREATE TABLE Orders (
    order_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id     INTEGER NOT NULL,
    order_date      TEXT NOT NULL,          -- ISO-8601 date
    status          TEXT NOT NULL
        CHECK (status IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled')),
    shipping_address TEXT,
    total_amount    REAL NOT NULL CHECK (total_amount >= 0),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- Order_Items: line items within each order (many-to-many between Orders and Products)
CREATE TABLE Order_Items (
    order_item_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id        INTEGER NOT NULL,
    product_id      INTEGER NOT NULL,
    quantity        INTEGER NOT NULL CHECK (quantity > 0),
    unit_price      REAL NOT NULL CHECK (unit_price > 0),
    discount        REAL NOT NULL DEFAULT 0
        CHECK (discount >= 0 AND discount <= 1),  -- fraction, e.g. 0.10 = 10%
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- Payments: one payment per order
CREATE TABLE Payments (
    payment_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id        INTEGER NOT NULL UNIQUE,
    payment_date    TEXT NOT NULL,          -- ISO-8601 date
    amount          REAL NOT NULL CHECK (amount >= 0),
    payment_method  TEXT NOT NULL
        CHECK (payment_method IN ('Credit Card', 'Debit Card', 'PayPal', 'Bank Transfer', 'Cash on Delivery')),
    payment_status  TEXT NOT NULL
        CHECK (payment_status IN ('Completed', 'Pending', 'Failed', 'Refunded')),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);
