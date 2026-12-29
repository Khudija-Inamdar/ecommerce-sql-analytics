-- ============================================================
-- Seed Data: E-Commerce Sales & Customer Analytics
-- ~120 realistic records across 5 tables
-- ============================================================

-- Customers (10)
INSERT INTO Customers (first_name, last_name, email, phone, city, state, country, customer_segment, created_at) VALUES
('John',      'Doe',          'john.doe@email.com',          '555-0101', 'New York',       'NY', 'USA', 'Gold',      '2023-01-15'),
('Jane',      'Smith',        'jane.smith@email.com',        '555-0102', 'Los Angeles',    'CA', 'USA', 'Silver',    '2023-02-20'),
('Robert',    'Johnson',      'robert.johnson@email.com',    '555-0103', 'Chicago',        'IL', 'USA', 'Bronze',    '2023-03-10'),
('Emily',     'Davis',        'emily.davis@email.com',       '555-0104', 'Houston',        'TX', 'USA', 'Platinum',  '2023-04-05'),
('Michael',   'Brown',        'michael.brown@email.com',     '555-0105', 'Phoenix',        'AZ', 'USA', 'Silver',    '2023-05-12'),
('Sarah',     'Wilson',       'sarah.wilson@email.com',      '555-0106', 'Philadelphia',   'PA', 'USA', 'Gold',      '2023-06-18'),
('David',     'Martinez',     'david.martinez@email.com',    '555-0107', 'San Antonio',    'TX', 'USA', 'Bronze',    '2023-07-22'),
('Lisa',      'Anderson',     'lisa.anderson@email.com',     '555-0108', 'San Diego',      'CA', 'USA', 'Platinum',  '2023-08-14'),
('James',     'Thompson',     'james.thompson@email.com',    '555-0109', 'Dallas',         'TX', 'USA', 'Silver',    '2023-09-30'),
('Patricia',  'Taylor',       'patricia.taylor@email.com',   '555-0110', 'San Jose',       'CA', 'USA', 'Gold',      '2023-10-25');

-- Products (12)
INSERT INTO Products (product_name, category, price, cost, stock_quantity, created_at) VALUES
('Laptop Pro 15"', 'Electronics', 1299.99, 850.00,  50, '2023-01-10'),
('Wireless Mouse', 'Electronics',   29.99,  12.00, 200, '2023-01-10'),
('Mechanical Keyboard', 'Electronics',  89.99,  45.00, 100, '2023-01-10'),
('USB-C Hub',      'Electronics',   45.00,  20.00, 150, '2023-01-10'),
('Running Shoes',  'Footwear',     120.00,  55.00,  80, '2023-02-01'),
('Denim Jeans',    'Clothing',      65.00,  28.00, 120, '2023-02-01'),
('Cotton T-Shirt', 'Clothing',      25.00,   8.00, 300, '2023-02-01'),
('Coffee Maker',   'Home & Kitchen', 79.99,  35.00,  60, '2023-03-01'),
('Blender',        'Home & Kitchen', 59.99,  25.00,  70, '2023-03-01'),
('Yoga Mat',       'Sports & Outdoors', 35.00,  15.00,  90, '2023-03-01'),
('Dumbbell Set',   'Sports & Outdoors', 150.00, 70.00,  40, '2023-03-01'),
('Water Bottle',   'Sports & Outdoors', 18.00,   6.00, 200, '2023-03-01');

-- Orders (25)
INSERT INTO Orders (customer_id, order_date, status, shipping_address, total_amount) VALUES
(1,  '2024-01-10', 'Delivered', '123 Broadway, New York, NY',        1329.98),
(2,  '2024-01-15', 'Delivered', '456 Sunset Blvd, Los Angeles, CA',   154.98),
(3,  '2024-01-22', 'Shipped',   '789 Michigan Ave, Chicago, IL',     200.00),
(4,  '2024-02-05', 'Delivered', '321 Main St, Houston, TX',          239.98),
(5,  '2024-02-10', 'Processing','654 Camelback Rd, Phoenix, AZ',      89.99),
(6,  '2024-02-18', 'Delivered', '987 Market St, Philadelphia, PA',   185.00),
(7,  '2024-03-01', 'Cancelled', '147 River Walk, San Antonio, TX',     0.00),
(8,  '2024-03-08', 'Delivered', '258 Harbor Dr, San Diego, CA',      350.00),
(9,  '2024-03-15', 'Shipped',   '369 Elm St, Dallas, TX',            145.00),
(10, '2024-03-22', 'Delivered', '741 Palm Ave, San Jose, CA',        279.98),
(1,  '2024-04-05', 'Delivered', '123 Broadway, New York, NY',         45.00),
(2,  '2024-04-12', 'Processing','456 Sunset Blvd, Los Angeles, CA',   195.00),
(3,  '2024-04-20', 'Delivered', '789 Michigan Ave, Chicago, IL',      90.00),
(4,  '2024-05-02', 'Delivered', '321 Main St, Houston, TX',          179.98),
(5,  '2024-05-10', 'Shipped',   '654 Camelback Rd, Phoenix, AZ',     240.00),
(6,  '2024-05-18', 'Delivered', '987 Market St, Philadelphia, PA',    35.00),
(7,  '2024-06-01', 'Pending',   '147 River Walk, San Antonio, TX',   180.00),
(8,  '2024-06-10', 'Delivered', '258 Harbor Dr, San Diego, CA',      219.98),
(9,  '2024-06-18', 'Shipped',   '369 Elm St, Dallas, TX',            125.00),
(10, '2024-07-01', 'Delivered', '741 Palm Ave, San Jose, CA',        299.98),
(1,  '2024-07-10', 'Delivered', '123 Broadway, New York, NY',         79.99),
(2,  '2024-07-20', 'Processing','456 Sunset Blvd, Los Angeles, CA',   160.00),
(3,  '2024-08-05', 'Delivered', '789 Michigan Ave, Chicago, IL',      55.00),
(4,  '2024-08-15', 'Delivered', '321 Main St, Houston, TX',          210.00),
(5,  '2024-08-25', 'Shipped',   '654 Camelback Rd, Phoenix, AZ',      95.00);

-- Order_Items (45)
INSERT INTO Order_Items (order_id, product_id, quantity, unit_price, discount) VALUES
-- Order 1: Laptop + Mouse
(1, 1, 1, 1299.99, 0.00), (1, 2, 1, 29.99, 0.00),
-- Order 2: Keyboard + T-Shirt
(2, 3, 1, 89.99, 0.00),   (2, 7, 2, 25.00, 0.00),
-- Order 3: Running Shoes x2
(3, 5, 2, 120.00, 0.00),  (3, 12, 1, 18.00, 0.10),
-- Order 4: Coffee Maker + Blender
(4, 8, 1, 79.99, 0.00),   (4, 9, 1, 59.99, 0.00),
-- Order 5: Keyboard
(5, 3, 1, 89.99, 0.00),
-- Order 6: Jeans + T-Shirt + Water Bottle
(6, 6, 1, 65.00, 0.00),   (6, 7, 2, 25.00, 0.00),  (6, 12, 1, 18.00, 0.00),
-- Order 7: Cancelled (no items)
-- Order 8: Laptop + Mouse
(8, 1, 1, 1299.99, 0.00), (8, 2, 1, 29.99, 0.00),
-- Order 9: Shoes + Jeans
(9, 5, 1, 120.00, 0.00),  (9, 6, 1, 65.00, 0.00),
-- Order 10: Keyboard + Mouse + Hub
(10, 3, 1, 89.99, 0.00),  (10, 2, 2, 29.99, 0.00),  (10, 4, 1, 45.00, 0.00),
-- Order 11: Hub
(11, 4, 1, 45.00, 0.00),
-- Order 12: Shoes + T-Shirt x3
(12, 5, 1, 120.00, 0.00), (12, 7, 3, 25.00, 0.00),
-- Order 13: Blender + Water Bottle
(13, 9, 1, 59.99, 0.00),  (13, 12, 2, 18.00, 0.00),
-- Order 14: Coffee Maker + Mouse
(14, 8, 1, 79.99, 0.00),  (14, 2, 2, 29.99, 0.00),
-- Order 15: Dumbbell Set + Yoga Mat
(15, 11, 1, 150.00, 0.00),(15, 10, 1, 35.00, 0.00),
-- Order 16: Yoga Mat
(16, 10, 1, 35.00, 0.00),
-- Order 17: Laptop (pending)
(17, 1, 1, 1299.99, 0.00),
-- Order 18: Keyboard + Mouse + Hub
(18, 3, 1, 89.99, 0.00),  (18, 2, 2, 29.99, 0.00),  (18, 4, 1, 45.00, 0.00),
-- Order 19: Jeans + T-Shirt
(19, 6, 1, 65.00, 0.00),  (19, 7, 2, 25.00, 0.00),
-- Order 20: Laptop + Shoes
(20, 1, 1, 1299.99, 0.00),(20, 5, 1, 120.00, 0.00),
-- Order 21: Coffee Maker
(21, 8, 1, 79.99, 0.00),
-- Order 22: Shoes + T-Shirt
(22, 5, 1, 120.00, 0.00), (22, 7, 1, 25.00, 0.00),
-- Order 23: Water Bottle x3
(23, 12, 3, 18.00, 0.00),
-- Order 24: Blender + Mouse + Hub
(24, 9, 1, 59.99, 0.00),  (24, 2, 2, 29.99, 0.00),  (24, 4, 1, 45.00, 0.00),
-- Order 25: Keyboard + Water Bottle
(25, 3, 1, 89.99, 0.00),  (25, 12, 1, 18.00, 0.00);

-- Payments (25)
INSERT INTO Payments (order_id, payment_date, amount, payment_method, payment_status) VALUES
(1,  '2024-01-10', 1329.98, 'Credit Card',     'Completed'),
(2,  '2024-01-15',  154.98, 'PayPal',          'Completed'),
(3,  '2024-01-22',  200.00, 'Debit Card',      'Completed'),
(4,  '2024-02-05',  239.98, 'Credit Card',     'Completed'),
(5,  '2024-02-10',   89.99, 'PayPal',          'Pending'),
(6,  '2024-02-18',  185.00, 'Credit Card',     'Completed'),
(7,  '2024-03-01',    0.00, 'Cash on Delivery','Refunded'),
(8,  '2024-03-08',  350.00, 'Credit Card',     'Completed'),
(9,  '2024-03-15',  145.00, 'Debit Card',      'Completed'),
(10, '2024-03-22',  279.98, 'PayPal',          'Completed'),
(11, '2024-04-05',   45.00, 'Bank Transfer',   'Completed'),
(12, '2024-04-12',  195.00, 'Credit Card',     'Pending'),
(13, '2024-04-20',   90.00, 'Debit Card',      'Completed'),
(14, '2024-05-02',  179.98, 'PayPal',          'Completed'),
(15, '2024-05-10',  240.00, 'Credit Card',     'Completed'),
(16, '2024-05-18',   35.00, 'PayPal',          'Completed'),
(17, '2024-06-01',  180.00, 'Credit Card',     'Pending'),
(18, '2024-06-10',  219.98, 'PayPal',          'Completed'),
(19, '2024-06-18',  125.00, 'Debit Card',      'Completed'),
(20, '2024-07-01',  299.98, 'Credit Card',     'Completed'),
(21, '2024-07-10',   79.99, 'PayPal',          'Completed'),
(22, '2024-07-20',  160.00, 'Credit Card',     'Pending'),
(23, '2024-08-05',   55.00, 'Debit Card',      'Completed'),
(24, '2024-08-15',  210.00, 'PayPal',          'Completed'),
(25, '2024-08-25',   95.00, 'Credit Card',     'Completed');
