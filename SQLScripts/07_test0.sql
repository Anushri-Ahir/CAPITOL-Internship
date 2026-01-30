-- test

-- t1: show tier + top products side-by-side
SELECT c.CustomerID,
       Tier = Loyalty.ufn_GetLoyaltyTier(c.CustomerID)
FROM Sales.Customer c
WHERE c.CustomerID IN (11000, 11001);

SELECT * FROM Loyalty.ufn_CustomerTopProducts(11000, 5);

-- t2: award points for a recent order and check ledger
DECLARE @RecentOrderID INT =
    (SELECT TOP 1 SalesOrderID FROM Sales.SalesOrderHeader ORDER BY OrderDate DESC);

EXEC Loyalty.usp_AwardPointsForOrder @RecentOrderID;
SELECT TOP 10 * FROM Loyalty.PointsLedger ORDER BY AwardedAt DESC;
