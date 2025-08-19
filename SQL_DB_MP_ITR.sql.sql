create database  MP_SQL_DB;
use MP_SQL_DB;
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100),
    Email VARCHAR(100)
);

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT,
    OrderDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    ProductName VARCHAR(100),
    Quantity INT,
    Price DECIMAL(10, 2),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);
INSERT INTO Customers (Name, Email) VALUES
('Alice Johnson', 'alice@example.com'),
('Bob Smith', 'bob@example.com'),
('Charlie Brown', 'charlie@example.com');

INSERT INTO Orders (CustomerID, OrderDate) VALUES
(1, '2024-03-01'),
(2, '2024-03-05'),
(1, '2024-03-10');

INSERT INTO OrderDetails (OrderID, ProductName, Quantity, Price) VALUES
(1, 'Laptop', 1, 1200.00),
(1, 'Mouse', 2, 25.00),
(2, 'Keyboard', 1, 100.00),
(3, 'Monitor', 1, 300.00),
(3, 'Mouse Pad', 1, 15.00);

/*Write a stored procedure GetCustomerOrders that takes a CustomerID as input 
and returns all orders placed by that customer, including Order ID, Order Date, Product Name, Quantity, and Price.*/
DELIMITER $$
CREATE PROCEDURE GetCustomerOrders(IN cust_id INT)
BEGIN
    SELECT o.OrderID, o.OrderDate, od.ProductName, od.Quantity, od.Price
    FROM Orders o
    JOIN OrderDetails od ON o.OrderID = od.OrderID
    WHERE o.CustomerID = cust_id;
END $$
DELIMITER ;

/*Write a stored procedure GetOrdersInRange that takes two dates as input and returns all
 orders within that date range, including Customer Name, Order ID, and Total Order Amount.*/
 DELIMITER $$
CREATE PROCEDURE GetOrdersInRange(IN start_date DATE, IN end_date DATE)
BEGIN
    SELECT c.Name AS CustomerName, o.OrderID,
           SUM(od.Quantity * od.Price) AS TotalOrderAmount
    FROM Orders o
    JOIN Customers c ON o.CustomerID = c.CustomerID
    JOIN OrderDetails od ON o.OrderID = od.OrderID
    WHERE o.OrderDate BETWEEN start_date AND end_date
    GROUP BY o.OrderID, c.Name;
END $$
DELIMITER ;

/*Write a stored procedure GetTopSpendingCustomers that 
returns the top N customers who have spent the most, along with their total spending.*/
DELIMITER $$
CREATE PROCEDURE GetTopSpendingCustomers(IN top_n INT)
BEGIN
    SELECT c.Name AS CustomerName,
           SUM(od.Quantity * od.Price) AS TotalSpent
    FROM Customers c
    JOIN Orders o ON c.CustomerID = o.CustomerID
    JOIN OrderDetails od ON o.OrderID = od.OrderID
    GROUP BY c.CustomerID, c.Name
    ORDER BY TotalSpent DESC
    LIMIT top_n;
END $$
DELIMITER ;

/*Write a stored procedure GetCustomerLastOrder that takes a CustomerID as input and returns 
the most recent order placed by that customer, including Order ID, Order Date, and Total Amount.*/
DELIMITER $$
CREATE PROCEDURE GetCustomerLastOrder(IN cust_id INT)
BEGIN
    SELECT o.OrderID, o.OrderDate,
           SUM(od.Quantity * od.Price) AS TotalAmount
    FROM Orders o
    JOIN OrderDetails od ON o.OrderID = od.OrderID
    WHERE o.CustomerID = cust_id
    GROUP BY o.OrderID, o.OrderDate
    ORDER BY o.OrderDate DESC
    LIMIT 1;
END $$
DELIMITER ;

/*Write a stored procedure GetProductSales that takes a Product Name as input and returns
 the total quantity sold and total revenue for that product.*/
 DELIMITER $$
CREATE PROCEDURE GetProductSales(IN product_name VARCHAR(100))
BEGIN
    SELECT od.ProductName,
           SUM(od.Quantity) AS TotalQuantitySold,
           SUM(od.Quantity * od.Price) AS TotalRevenue
    FROM OrderDetails od
    WHERE od.ProductName = product_name
    GROUP BY od.ProductName;
END $$
DELIMITER ;

