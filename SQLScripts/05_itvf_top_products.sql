
USE AdventureWorks2019;
GO

IF OBJECT_ID(N'Loyalty.ufn_CustomerTopProducts', N'IF') IS NOT NULL
    DROP FUNCTION Loyalty.ufn_CustomerTopProducts;
GO

CREATE FUNCTION Loyalty.ufn_CustomerTopProducts
(
    @CustomerID INT,
    @TopN       INT = 5
)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP(@TopN)
           p.ProductID,
           p.Name               AS ProductName,
           SUM(d.OrderQty)      AS TotalQty,
           SUM(d.LineTotal)     AS TotalRevenue
    FROM Sales.SalesOrderHeader AS h
    JOIN Sales.SalesOrderDetail AS d ON d.SalesOrderID = h.SalesOrderID
    JOIN Production.Product      AS p ON p.ProductID     = d.ProductID
    WHERE h.CustomerID = @CustomerID
      AND ISNULL(h.Status,0) <> 6
      AND h.OrderDate >= DATEADD(DAY, -365, CAST(SYSDATETIME() AS DATE))
    GROUP BY p.ProductID, p.Name
    ORDER BY TotalQty DESC, TotalRevenue DESC
);
GO


--test


SELECT *
FROM Loyalty.ufn_CustomerTopProducts(11000, 3);
