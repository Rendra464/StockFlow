SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT COUNT(*)
FROM Orders o
JOIN Customers c ON c.Id = o.CustomerId
WHERE o.OrderNumber LIKE 'ORD-202606%' OR c.Name LIKE 'ORD-202606%';

SELECT o.Id, o.OrderNumber, c.Name, o.Status, o.TotalAmount, o.CreatedAt
FROM Orders o
JOIN Customers c ON c.Id = o.CustomerId
WHERE o.OrderNumber LIKE 'ORD-202606%' OR c.Name LIKE 'ORD-202606%'
ORDER BY o.CreatedAt DESC
OFFSET 0 ROWS FETCH NEXT 25 ROWS ONLY;