
USE AdventureWorks2019;
GO
IF OBJECT_ID(N'Loyalty.ufn_GetLoyaltyTier', N'FN') IS NOT NULL
    DROP FUNCTION Loyalty.ufn_GetLoyaltyTier;
GO
CREATE FUNCTION Loyalty.ufn_GetLoyaltyTier
(
    @CustomerID INT
)
RETURNS NVARCHAR(10)
AS
BEGIN
    DECLARE @total DECIMAL(18,2) =
    (
        SELECT SUM(CAST(soh.SubTotal AS DECIMAL(18,2)))
        FROM Sales.SalesOrderHeader AS soh
        WHERE soh.CustomerID = @CustomerID
          AND ISNULL(soh.Status,0) <> 6   
    );

    DECLARE @tier NVARCHAR(10) = 
        CASE 
            WHEN @total >= 20000 THEN N'Gold'
            WHEN @total >=  7500 THEN N'Silver'
            ELSE N'Bronze'
        END;

    RETURN @tier;
END
GO


--test
SELECT TOP (5)
       c.CustomerID,
       Tier = Loyalty.ufn_GetLoyaltyTier(c.CustomerID)
FROM Sales.Customer AS c;
