
USE AdventureWorks2019;
GO
IF OBJECT_ID(N'Loyalty.usp_AwardPointsForOrder', N'P') IS NOT NULL
    DROP PROCEDURE Loyalty.usp_AwardPointsForOrder;
GO
CREATE PROCEDURE Loyalty.usp_AwardPointsForOrder
    @SalesOrderID INT
AS
BEGIN
    SET NOCOUNT ON;

   
    DECLARE @CustomerID INT, @SubTotal DECIMAL(18,2), @OrderDate DATETIME;
    SELECT @CustomerID = soh.CustomerID,
           @SubTotal   = CAST(soh.SubTotal AS DECIMAL(18,2)),
           @OrderDate  = soh.OrderDate
    FROM Sales.SalesOrderHeader AS soh
    WHERE soh.SalesOrderID = @SalesOrderID;

    IF @CustomerID IS NULL
        RETURN; 

   
    DECLARE @IsFirst BIT = CASE WHEN EXISTS
    (
        SELECT 1
        FROM Sales.SalesOrderHeader s
        WHERE s.CustomerID = @CustomerID
          AND s.OrderDate < @OrderDate
    ) THEN 0 ELSE 1 END;

    
    DECLARE @Points INT = FLOOR(@SubTotal / 10.0) + CASE WHEN @IsFirst = 1 THEN 100 ELSE 0 END;

    INSERT INTO Loyalty.PointsLedger (CustomerID, SalesOrderID, Points, Reason)
    VALUES (@CustomerID, @SalesOrderID, @Points,
            CONCAT(N'Order points (', @Points, N')',
                   CASE WHEN @IsFirst = 1 THEN N' + first-order bonus' ELSE N'' END));
END
GO


--test

DECLARE @aOrderID INT = (SELECT TOP 1 SalesOrderID FROM Sales.SalesOrderHeader ORDER BY OrderDate DESC);
EXEC Loyalty.usp_AwardPointsForOrder @SalesOrderID = @aOrderID;

SELECT TOP 5 * FROM Loyalty.PointsLedger ORDER BY AwardedAt DESC;
