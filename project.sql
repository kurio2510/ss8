CREATE DATABASE SalesManagement;
USE SalesManagement;

CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    gender INT default 1 not null CHECK (gender >= 0 and gender <= 1),
    birth_date DATE
);

CREATE TABLE Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL default 1,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE `Order` (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES `Order`(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer (full_name, email, gender, birth_date) VALUES
('Nguyen Van A', 'a@gmail.com', 1, '2000-01-01'),
('Tran Thi B', 'b@gmail.com', 0, '1998-05-10'),
('Le Van C', 'c@gmail.com', 1, '2005-07-20'),
('Pham Thi D', 'd@gmail.com', 0, '2002-09-15'),
('Hoang Van E', 'e@gmail.com', 1, '1995-12-30');

INSERT INTO Category (category_name) VALUES
('Điện tử'),
('Thời trang'),
('Gia dụng'),
('Sách'),
('Thực phẩm');

INSERT INTO Product (product_name, price, category_id) VALUES
('Laptop', 1500, 1),
('Điện thoại', 800, 1),
('Áo sơ mi', 40, 2),
('Nồi cơm', 100, 3),
('Tiểu thuyết', 20, 4);

INSERT INTO `Order` (customer_id, status) VALUES
(1, 'Completed'),
(2, 'Pending'),
(3, 'Completed'),
(1, 'Cancelled'),
(4, 'Completed');

INSERT INTO Order_Detail VALUES
(1, 1, 1, 1500),
(1, 2, 2, 800),
(2, 3, 1, 40),
(3, 4, 1, 100),
(5, 5, 3, 20);

UPDATE Product
SET price = 1700
WHERE product_id = 1;

UPDATE Customer
SET email = 'newemail@gmail.com'
WHERE customer_id = 1;

DELETE FROM Order_Detail
WHERE order_id = 4;
-- 1 
SELECT full_name AS 'Name',email AS 'Email',
CASE WHEN gender = 1 THEN 'Nam' ELSE 'Nữ'
END AS 'Gender'
FROM Customer;
-- 2
SELECT *, YEAR(NOW()) - YEAR(birth_date) AS Age
FROM Customer
ORDER BY Age ASC
LIMIT 3;
-- 3
SELECT `Order`.order_id, Customer.full_name, `Order`.order_date
FROM `Order`
JOIN Customer ON `Order`.customer_id = Customer.customer_id;
-- 4
SELECT category_id, COUNT(*) AS total_products
FROM Product
GROUP BY category_id
HAVING COUNT(*) >= 2;
-- 5
SELECT *
FROM Product
WHERE price > (SELECT AVG(price) FROM Product);
-- 6
SELECT *
FROM Customer
WHERE customer_id NOT IN (SELECT customer_id FROM `Order`);
-- 7
SELECT Category.category_name, SUM(Order_Detail.quantity * Order_Detail.price) AS revenue
FROM Category 
JOIN Product ON Category.category_id = Product.category_id
JOIN Order_Detail ON Product.product_id = Order_Detail.product_id
GROUP BY Category .category_id
HAVING revenue > (
SELECT AVG(total_revenue) * 1.2
FROM (
SELECT SUM(Order_Detail.quantity * Order_Detail.price) AS total_revenue
FROM Order_Detail 
JOIN Product ON Order_Detail.product_id = Product.product_id
GROUP BY Product.category_id
) t);
-- 8
SELECT *
FROM Product p
WHERE price = (
SELECT MAX(price)
FROM Product
WHERE category_id = p.category_id
);
-- 9
SELECT full_name
FROM Customer
WHERE customer_id IN (SELECT customer_id FROM `Order`
WHERE order_id IN (SELECT order_id FROM Order_Detail
WHERE product_id IN (SELECT product_id FROM Product
WHERE category_id = (SELECT category_id FROM Category
WHERE category_name = 'Điện tử'))))
AND customer_id IN (
SELECT customer_id
FROM `Order`
GROUP BY customer_id
HAVING COUNT(*) >= 2
);