create database dbms;
use dbms;
CREATE TABLE Customers (
    customer_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    city VARCHAR(50),
    age INT
);

CREATE TABLE Categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100)
);

CREATE TABLE Suppliers (
    supplier_id SERIAL PRIMARY KEY,
    supplier_name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE Products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    category_id INT REFERENCES Categories(category_id),
    supplier_id INT REFERENCES Suppliers(supplier_id),
    price DECIMAL(10,2),
    stock INT
);

CREATE TABLE Orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES Customers(customer_id),
    order_date DATE,
    total_amount DECIMAL(10,2)
);

CREATE TABLE OrderItems (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES Orders(order_id),
    product_id INT REFERENCES Products(product_id),
    quantity INT,
    price DECIMAL(10,2)
);

CREATE TABLE Payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES Orders(order_id),
    payment_date DATE,
    payment_mode VARCHAR(50),
    amount DECIMAL(10,2)
);

-- Customers
INSERT INTO Customers (name, email, city, age) VALUES
('Ananya', 'ananya@gmail.com', 'Delhi', 24),
('Ravi', 'ravi@gmail.com', 'Mumbai', 32),
('Neha', 'neha@gmail.com', 'Pune', 28),
('Karan', 'karan@gmail.com', 'Delhi', 40),
('Priya', 'priya@gmail.com', 'Chennai', 22);

-- Categories
INSERT INTO Categories (category_name) VALUES
('Electronics'), ('Clothing'), ('Home Appliances'), ('Books'), ('Sports');


-- Suppliers
INSERT INTO Suppliers (supplier_name, city) VALUES
('TechnoSupply', 'Delhi'),
('StyleHub', 'Mumbai'),
('HomeWorld', 'Pune'),
('BooksVooks', 'Delhi'),
('SportyPro', 'Bangalore');

-- Products
INSERT INTO Products (product_name, category_id, supplier_id, price, stock) VALUES
('Laptop', 1, 1, 60000, 10),
('T-Shirt', 2, 2, 800, 100),
('Microwave', 3, 3, 7500, 20),
('Novel', 4, 4, 500, 50),
('Cricket Bat', 5, 5, 1500, 15),
('Headphones', 1, 1, 2000, 40),
('Jeans', 2, 2, 1200, 60);

-- Orders
INSERT INTO Orders (customer_id, order_date, total_amount) VALUES
(1, '2025-10-01', 60500),
(2, '2025-10-02', 3800),
(3, '2025-10-03', 8000),
(4, '2025-10-05', 2600),
(5, '2025-10-06', 500);

INSERT INTO Orders (customer_id, order_date, total_amount) VALUES
(7, '2025-11-07', 4500);


-- Order Items
INSERT INTO OrderItems (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 60000),
(1, 4, 1, 500),
(2, 2, 2, 1600),
(2, 7, 2, 2400),
(3, 3, 1, 7500),
(3, 6, 1, 2000),
(4, 5, 1, 1500),
(4, 2, 1, 800),
(5, 4, 1, 500);

-- Payments
INSERT INTO Payments (order_id, payment_date, payment_mode, amount) VALUES
(1, '2025-10-01', 'Credit Card', 60500),
(2, '2025-10-02', 'UPI', 3800),
(3, '2025-10-03', 'Net Banking', 8000),
(4, '2025-10-05', 'UPI', 2300),
(5, '2025-10-06', 'Wallet', 500);
SELECT * FROM Suppliers;


-- 1.Find the average price per category.
SELECT c.category_name, AVG(p.price) AS avg_price
FROM Products p
JOIN Categories c ON p.category_id = c.category_id
GROUP BY c.category_name;

-- 2.Find customers who spent more than ₹10,000 in total.
SELECT c.name, SUM(o.total_amount) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.name
HAVING SUM(o.total_amount) > 10000;

-- 3.Show customers who ordered products from multiple categories.
SELECT c.name
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN OrderItems oi ON o.order_id = oi.order_id
JOIN Products p ON oi.product_id = p.product_id
GROUP BY c.name
HAVING COUNT(DISTINCT p.category_id) > 1;

-- 4.Find the category that generated the highest sales.
SELECT c.category_name, SUM(oi.price) AS total_sales
FROM OrderItems oi
JOIN Products p ON oi.product_id = p.product_id
JOIN Categories c ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY total_sales DESC
LIMIT 1;

-- 5.Find products priced above their category average.
SELECT p.product_name, p.price, c.category_name
FROM Products p
JOIN Categories c ON p.category_id = c.category_id
WHERE p.price > (
  SELECT AVG(price) FROM Products WHERE category_id = p.category_id
);

-- 6.Find the supplier with maximum total stock across all their products.
SELECT s.supplier_name, SUM(p.stock) AS total_stock
FROM Suppliers s
JOIN Products p ON s.supplier_id = p.supplier_id
GROUP BY s.supplier_name
ORDER BY total_stock DESC
LIMIT 1;

-- 7.Find all customers who ordered the same products as ‘Ananya’.
SELECT DISTINCT c2.name
FROM Orders o1
JOIN Customers c1 ON o1.customer_id = c1.customer_id
JOIN OrderItems oi1 ON o1.order_id = oi1.order_id
JOIN OrderItems oi2 ON oi1.product_id = oi2.product_id
JOIN Orders o2 ON oi2.order_id = o2.order_id
JOIN Customers c2 ON o2.customer_id = c2.customer_id
WHERE c1.name = 'Ananya' AND c2.name != 'Ananya';

-- 8.Find top 3 products by total sales quantity.
SELECT p.product_name, SUM(oi.quantity) AS total_sold
FROM OrderItems oi
JOIN Products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sold DESC
LIMIT 3;

-- 9.Find supplier(s) who supply the same category as 'TechSupply'.
SELECT DISTINCT s2.supplier_name
FROM Products p1
JOIN Suppliers s1 ON p1.supplier_id = s1.supplier_id
JOIN Products p2 ON p1.category_id = p2.category_id
JOIN Suppliers s2 ON p2.supplier_id = s2.supplier_id
WHERE s1.supplier_name = 'TechnoSupply' AND s2.supplier_name != 'TechnoSupply';

-- 10.Find customers who bought all products from a category (e.g., ‘Clothing’).
SELECT c.name
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN OrderItems oi ON o.order_id = oi.order_id
JOIN Products p ON oi.product_id = p.product_id
JOIN Categories cat ON p.category_id = cat.category_id
WHERE cat.category_name = 'Clothing'
GROUP BY c.name
HAVING COUNT(DISTINCT p.product_id) = (
  SELECT COUNT(*) FROM Products p2
  JOIN Categories c2 ON p2.category_id = c2.category_id
  WHERE c2.category_name = 'Clothing'
);

-- 11.Create a view of total sales per supplier
CREATE VIEW SupplierSales AS
SELECT s.supplier_name, SUM(oi.price) AS total_sales
FROM Suppliers s
JOIN Products p ON s.supplier_id = p.supplier_id
JOIN OrderItems oi ON p.product_id = oi.product_id
GROUP BY s.supplier_name;

-- 12.See the first 5 rows
SELECT * FROM SupplierSales ; 

-- 13.Find customers who placed consecutive-day orders.
SELECT DISTINCT c.name
FROM Customers c
JOIN Orders o1 ON c.customer_id = o1.customer_id
JOIN Orders o2 ON c.customer_id = o2.customer_id
WHERE o2.order_date = DATE_ADD(o1.order_date, INTERVAL 1 DAY)
  -- Optional: Ensure o1 and o2 are different orders if multiple orders can occur on the same day
  AND o1.order_id != o2.order_id;
  
  -- 14.Find customers who paid less than their total order amount (partial payment).
SELECT c.name, o.order_id, o.total_amount, SUM(p.amount) AS paid
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Payments p ON o.order_id = p.order_id
GROUP BY c.name, o.order_id, o.total_amount
HAVING SUM(p.amount) < o.total_amount;

-- 15.Find categories where the most expensive product’s supplier is also the one with the lowest-priced product in that category
SELECT DISTINCT c.category_name
FROM Categories c
WHERE (
    SELECT supplier_id FROM Products
    WHERE category_id = c.category_id
    ORDER BY price DESC LIMIT 1
) = (
    SELECT supplier_id FROM Products
    WHERE category_id = c.category_id
    ORDER BY price ASC LIMIT 1
);

-- 16.Find customers who have made payments in every available payment mode
SELECT c.name
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Payments p ON o.order_id = p.order_id
GROUP BY c.name
HAVING COUNT(DISTINCT p.payment_mode) = (
    SELECT COUNT(DISTINCT payment_mode) FROM Payments
);

-- 17 Find the product with the second-highest price
SELECT product_name, price
FROM Products
WHERE price = (
    SELECT DISTINCT price
    FROM Products
    ORDER BY price DESC
    LIMIT 1 OFFSET 1
);

-- 18 Find total revenue per month.
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    SUM(total_amount) AS revenue
FROM Orders
GROUP BY month
ORDER BY month;


INSERT INTO Suppliers (supplier_name, city) VALUES
('ElectroWorld', 'Hyderabad');

INSERT INTO Products (product_name, category_id, supplier_id, price, stock) VALUES
('Smartwatch', 1, 6, 5500, 25);
INSERT INTO Suppliers (supplier_name, city)
VALUES ('GadgetZone', 'Delhi');

SELECT * FROM Suppliers;

SELECT product_id, product_name, category_id, supplier_id 
FROM Products
ORDER BY product_id;


INSERT INTO Products (product_name, category_id, supplier_id, price, stock) VALUES
('Laptop', 1, 1, 60000, 10),              -- TechnoSupply
('Headphones', 1, 1, 2000, 40),           -- TechnoSupply

('Smartwatch', 1, 6, 5500, 25),           -- ElectroWorld
('Bluetooth Speaker', 1, 7, 3000, 30);    -- GadgetZone





