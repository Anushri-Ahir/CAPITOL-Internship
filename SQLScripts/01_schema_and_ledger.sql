
USE AdventureWorks2019;
GO


IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'Loyalty')
    EXEC('CREATE SCHEMA Loyalty');
GO


IF OBJECT_ID(N'Loyalty.PointsLedger', N'U') IS NULL
BEGIN
    CREATE TABLE Loyalty.PointsLedger
    (
        LedgerID     INT IDENTITY(1,1) PRIMARY KEY,
        CustomerID   INT             NOT NULL,
        SalesOrderID INT             NULL,      -- can be null for manual adjustments
        Points       INT             NOT NULL,
        Reason       NVARCHAR(100)   NOT NULL,
        AwardedAt    DATETIME2(0)    NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO
