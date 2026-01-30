
USE AdventureWorks2019;
GO
IF OBJECT_ID(N'Sales.trg_AwardPoints_OnOrderInsert', N'TR') IS NOT NULL
    DROP TRIGGER Sales.trg_AwardPoints_OnOrderInsert;
GO
CREATE TRIGGER Sales.trg_AwardPoints_OnOrderInsert
ON Sales.SalesOrderHeader
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH Base AS
    (
        SELECT i.SalesOrderID, i.CustomerID, i.OrderDate, CAST(i.SubTotal AS DECIMAL(18,2)) AS SubTotal
        FROM inserted AS i
    ),
    FirstOrder AS
    (
        SELECT b.SalesOrderID,
               IsFirst = CASE WHEN NOT EXISTS
               (
                   SELECT 1
                   FROM Sales.SalesOrderHeader s
                   WHERE s.CustomerID = b.CustomerID
                     AND s.OrderDate   < b.OrderDate
               ) THEN 1 ELSE 0 END
        FROM Base b
    )
    INSERT INTO Loyalty.PointsLedger (CustomerID, SalesOrderID, Points, Reason)
    SELECT b.CustomerID,
           b.SalesOrderID,
           Points = FLOOR(b.SubTotal / 10.0) + CASE WHEN f.IsFirst = 1 THEN 100 ELSE 0 END,
           Reason = CONCAT(N'Order points (',
                           FLOOR(b.SubTotal / 10.0) + CASE WHEN f.IsFirst = 1 THEN 100 ELSE 0 END,
                           N')', CASE WHEN f.IsFirst = 1 THEN N' + first-order bonus' ELSE N'' END)
    FROM Base b
    JOIN FirstOrder f ON f.SalesOrderID = b.SalesOrderID;
END
GO
