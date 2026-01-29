
--output 
DROP TABLE IF EXISTS #People;
CREATE TABLE #People (
    PersonID INT PRIMARY KEY,
    FirstName NVARCHAR(50)
);

INSERT INTO #People VALUES
(1, N'Ava'),
(2, N'Ben');


UPDATE P
SET FirstName = FirstName + N'_NEW'
OUTPUT
    deleted.PersonID      AS PersonID,
    deleted.FirstName     AS OldFirstName,
    inserted.FirstName    AS NewFirstName
FROM #People AS P;


--insert
DROP TABLE IF EXISTS #Log;
CREATE TABLE #Log (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    Message NVARCHAR(100)
);


INSERT INTO #Log (Message)
OUTPUT inserted.LogID, inserted.Message
VALUES (N'Hello'), (N'World');



--delete
DROP TABLE IF EXISTS #Products;
CREATE TABLE #Products (
    ProductID INT PRIMARY KEY,
    Name NVARCHAR(50),
    Price MONEY
);

INSERT INTO #Products VALUES
(1, N'Pen', 2.00),
(2, N'Notebook', 5.00),
(3, N'Bag', 25.00);


DELETE FROM #Products
OUTPUT
    deleted.ProductID,
    deleted.Name,
    deleted.Price
WHERE Price < 5.00;


--into

USE AdventureWorks2019;
GO


DROP TABLE IF EXISTS #Price;
CREATE TABLE #Price (
    ProductID INT PRIMARY KEY,
    Name NVARCHAR(50),
    ListPrice MONEY
);
INSERT INTO #Price VALUES
(10, N'Cable', 10.00),
(11, N'Adapter', 12.00);


DROP TABLE IF EXISTS #PriceLog;
CREATE TABLE #PriceLog (
    LogTime   DATETIME2(0),
    ProductID INT,
    OldPrice  MONEY,
    NewPrice  MONEY
);


UPDATE P
SET ListPrice = ListPrice + 1.00
OUTPUT
    SYSUTCDATETIME(),    
    inserted.ProductID,  
    deleted.ListPrice,   
    inserted.ListPrice   
INTO #PriceLog (LogTime, ProductID, OldPrice, NewPrice)
FROM #Price AS P;

SELECT * FROM #PriceLog ORDER BY LogTime;





-- merge
DROP TABLE IF EXISTS #T;
DROP TABLE IF EXISTS #S;
GO


CREATE TABLE #T (ID INT PRIMARY KEY, Val NVARCHAR(20));
CREATE TABLE #S (ID INT PRIMARY KEY, Val NVARCHAR(20));

INSERT INTO #T VALUES (1, N'A'), (2, N'B');
INSERT INTO #S VALUES (2, N'B2'), (3, N'C');
GO


DECLARE @MergeLog TABLE (
    ID INT,
    OldVal NVARCHAR(20) NULL,
    NewVal NVARCHAR(20) NULL
);


MERGE #T AS T
USING #S AS S
    ON T.ID = S.ID
WHEN MATCHED THEN
    UPDATE SET T.Val = S.Val
WHEN NOT MATCHED BY TARGET THEN
    INSERT (ID, Val) VALUES (S.ID, S.Val)
WHEN NOT MATCHED BY SOURCE THEN
    DELETE
OUTPUT
    COALESCE(inserted.ID, deleted.ID) AS ID,
    deleted.Val AS OldVal,   
    inserted.Val AS NewVal   
INTO @MergeLog (ID, OldVal, NewVal)
;

SELECT
    CASE
        WHEN OldVal IS NULL AND NewVal IS NOT NULL THEN 'INSERT'
        WHEN OldVal IS NOT NULL AND NewVal IS NULL THEN 'DELETE'
        ELSE 'UPDATE'
    END AS ActionTaken,
    ID,
    OldVal,
    NewVal
FROM @MergeLog
ORDER BY ID;


SELECT * FROM #T ORDER BY ID;

