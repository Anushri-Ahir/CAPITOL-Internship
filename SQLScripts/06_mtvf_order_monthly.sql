
USE AdventureWorks2019;
GO


IF OBJECT_ID(N'Loyalty.ufn_CustomerOrderMonthly', N'TF') IS NOT NULL
    DROP FUNCTION Loyalty.ufn_CustomerOrderMonthly;
GO

CREATE FUNCTION Loyalty.ufn_CustomerOrderMonthly
(
    @CustomerID INT,
    @FromDate   DATE,
    @ToDate     DATE
)
RETURNS @Summary TABLE
(
    YearMonth CHAR(7),              
    Orders    INT,
    Items     INT,
    Revenue   DECIMAL(18,2)
)
AS
BEGIN
   
    DECLARE @ToDatePlus1 DATE = DATEADD(DAY, 1, @ToDate);

    INSERT INTO @Summary (YearMonth, Orders, Items, Revenue)
    SELECT CONVERT(CHAR(7), h.OrderDate, 126) AS YearMonth,
           COUNT(DISTINCT h.SalesOrderID)     AS Orders,
           SUM(d.OrderQty)                    AS Items,
           SUM(CAST(d.LineTotal AS DECIMAL(18,2))) AS Revenue
    FROM Sales.SalesOrderHeader AS h
    INNER JOIN Sales.SalesOrderDetail AS d
        ON d.SalesOrderID = h.SalesOrderID
    WHERE h.CustomerID = @CustomerID
      AND ISNULL(h.Status,0) <> 6
      AND h.OrderDate >= @FromDate
      AND h.OrderDate <  @ToDatePlus1
    GROUP BY CONVERT(CHAR(7), h.OrderDate, 126)
    ORDER BY CONVERT(CHAR(7), h.OrderDate, 126);

    RETURN;
END
GO


--test

USE AdventureWorks2019;
GO

DECLARE @cid INT =
(
    SELECT TOP (1) CustomerID
    FROM Sales.SalesOrderHeader
    WHERE OrderDate BETWEEN '2011-01-01' AND '2014-12-31'
      AND ISNULL(Status,0) <> 6
    ORDER BY OrderDate DESC
);

SELECT *
FROM Loyalty.ufn_CustomerOrderMonthly(@cid, '2011-01-01', '2014-12-31')
ORDER BY YearMonth;
