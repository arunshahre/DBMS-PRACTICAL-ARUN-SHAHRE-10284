/*
 * Name: ARUN SHAHRE
 * Roll Number: RU-25-10284
 * Unit Number: Unit 4
 * Question Number: Q4.2
 * Practical Title: Normalization Case Study: 1NF to BCNF
 */

-- Original Unnormalized/1NF table:
-- Order_Flat(Order_ID, Order_Date, Customer_ID, Customer_Name, Customer_City,
--            Product_ID, Product_Name, Unit_Price, Quantity)
-- Candidate Key: (Order_ID, Product_ID)
-- Functional Dependencies:
--   Order_ID    -> Order_Date, Customer_ID, Customer_Name, Customer_City (partial)
--   Customer_ID -> Customer_Name, Customer_City (transitive)
--   Product_ID  -> Product_Name, Unit_Price (partial)
--   (Order_ID, Product_ID) -> Quantity

-- Lossless & Dependency-Preserving BCNF Decomposition:
DROP SCHEMA IF EXISTS u4_q4_2 CASCADE;
CREATE SCHEMA u4_q4_2;
SET search_path TO u4_q4_2;

CREATE TABLE Customer (
    customer_id   SERIAL PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    customer_city VARCHAR(80) NOT NULL
);

CREATE TABLE Product (
    product_id   SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    unit_price   NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);

CREATE TABLE Orders (
    order_id    SERIAL PRIMARY KEY,
    order_date  DATE NOT NULL,
    customer_id INT NOT NULL REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Item (
    order_id   INT NOT NULL REFERENCES Orders(order_id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES Product(product_id),
    quantity   INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO Customer (customer_name, customer_city) VALUES
    ('D. Abhijay', 'Bhilai'),
    ('Ayush Singh', 'Raipur');

INSERT INTO Product (product_name, unit_price) VALUES
    ('Mechanical Keyboard', 3499.00),
    ('Wireless Mouse',      1299.00);

INSERT INTO Orders (order_date, customer_id) VALUES
    ('2026-12-20', 1),
    ('2026-12-21', 2);

INSERT INTO Order_Item (order_id, product_id, quantity) VALUES
    (1, 1, 1), (1, 2, 2), (2, 2, 1);

-- Lossless join reconstruction of the original flat view:
SELECT o.order_id, o.order_date, c.customer_id, c.customer_name, c.customer_city,
       p.product_id, p.product_name, p.unit_price, oi.quantity
FROM Orders o
JOIN Customer c    ON o.customer_id = c.customer_id
JOIN Order_Item oi ON o.order_id = oi.order_id
JOIN Product p     ON oi.product_id = p.product_id
ORDER BY o.order_id, p.product_id;
