/*
Project: India E-Commerce Sales Performance
Platform: Microsoft SQL Server
Source: Kaggle E-Commerce Data (benroshan/ecommerce-data)

Import the three Kaggle files into dbo.RawOrders, dbo.RawOrderDetails,
and dbo.RawSalesTarget before running the cleaning views below.
Import all source fields as NVARCHAR to preserve the original values.
*/
IF SCHEMA_ID('dbo') IS NULL EXEC('CREATE SCHEMA dbo');
GO

DROP VIEW IF EXISTS dbo.vw_SalesPerformance;
DROP VIEW IF EXISTS dbo.vw_SalesTargets;
DROP VIEW IF EXISTS dbo.vw_OrdersClean;
GO

/* Create raw landing tables once. If they already exist, retain them. */
IF OBJECT_ID('dbo.RawOrders','U') IS NULL
CREATE TABLE dbo.RawOrders (
    [Order ID] NVARCHAR(100) NULL,
    [Order Date] NVARCHAR(100) NULL,
    [CustomerName] NVARCHAR(200) NULL,
    [State] NVARCHAR(200) NULL,
    [City] NVARCHAR(200) NULL
);
GO
IF OBJECT_ID('dbo.RawOrderDetails','U') IS NULL
CREATE TABLE dbo.RawOrderDetails (
    [Order ID] NVARCHAR(100) NULL,
    [Amount] NVARCHAR(100) NULL,
    [Profit] NVARCHAR(100) NULL,
    [Quantity] NVARCHAR(100) NULL,
    [Category] NVARCHAR(200) NULL,
    [Sub-Category] NVARCHAR(200) NULL
);
GO
IF OBJECT_ID('dbo.RawSalesTarget','U') IS NULL
CREATE TABLE dbo.RawSalesTarget (
    [Month of Order Date] NVARCHAR(100) NULL,
    [Category] NVARCHAR(200) NULL,
    [Target] NVARCHAR(100) NULL
);
GO

/* Standardize and validate the one-row-per-order header table. */
CREATE VIEW dbo.vw_OrdersClean AS
WITH normalized AS (
    SELECT
        NULLIF(LTRIM(RTRIM([Order ID])), '') AS OrderID,
        NULLIF(LTRIM(RTRIM([Order Date])), '') AS OrderDateText,
        NULLIF(LTRIM(RTRIM([CustomerName])), '') AS CustomerName,
        NULLIF(LTRIM(RTRIM([State])), '') AS StateName,
        NULLIF(LTRIM(RTRIM([City])), '') AS City
    FROM dbo.RawOrders
), parsed AS (
    SELECT *, COALESCE(
        TRY_CONVERT(date, OrderDateText, 105), -- dd-mm-yyyy (Kaggle source format)
        TRY_CONVERT(date, OrderDateText, 23),  -- yyyy-mm-dd
        TRY_CONVERT(date, OrderDateText, 101), -- mm/dd/yyyy
        TRY_CONVERT(date, OrderDateText, 103), -- dd/mm/yyyy
        TRY_CONVERT(date, OrderDateText)       -- server locale fallback
    ) AS OrderDate
    FROM normalized
), ranked AS (
    SELECT *, ROW_NUMBER() OVER (
        PARTITION BY OrderID
        ORDER BY CASE WHEN OrderDate IS NULL THEN 1 ELSE 0 END,
                 OrderDate DESC, CustomerName, StateName, City
    ) AS duplicate_rank
    FROM parsed
    WHERE OrderID IS NOT NULL
)
SELECT
    OrderID,
    OrderDate,
    NULLIF(UPPER(CustomerName), '') AS CustomerName,
    CASE
        WHEN UPPER(City) IN ('DELHI','NEW DELHI') THEN 'Delhi'
        WHEN UPPER(StateName) IN ('KERALA','KERALA ') THEN 'Kerala'
        WHEN UPPER(StateName) IN ('DELHI','NCT OF DELHI') THEN 'Delhi'
        WHEN UPPER(StateName) IN ('JAMMU & KASHMIR','JAMMU AND KASHMIR') THEN 'Jammu and Kashmir'
        ELSE UPPER(LEFT(StateName,1)) + LOWER(SUBSTRING(StateName,2,199))
    END AS StateName,
    CASE
        WHEN UPPER(City)='BANGALORE' THEN 'Bengaluru'
        WHEN UPPER(City)='SIMLA' THEN 'Shimla'
        ELSE UPPER(LEFT(City,1)) + LOWER(SUBSTRING(City,2,199))
    END AS City
FROM ranked
WHERE duplicate_rank = 1
  AND OrderDate IS NOT NULL;
GO

/* Normalize monthly targets and safely parse common date representations. */
CREATE VIEW dbo.vw_SalesTargets AS
WITH normalized AS (
    SELECT
        NULLIF(LTRIM(RTRIM([Month of Order Date])), '') AS TargetMonthText,
        NULLIF(LTRIM(RTRIM([Category])), '') AS Category,
        TRY_CONVERT(decimal(18,2), NULLIF(REPLACE(REPLACE(LTRIM(RTRIM([Target])), ',', ''), '₹', ''), '')) AS TargetAmount
    FROM dbo.RawSalesTarget
), parsed AS (
    SELECT *, COALESCE(
        TRY_CONVERT(date, TargetMonthText, 6),   -- e.g. Apr-18
        TRY_CONVERT(date, TargetMonthText, 23),
        TRY_CONVERT(date, TargetMonthText, 101),
        TRY_CONVERT(date, TargetMonthText, 103),
        TRY_CONVERT(date, '01-' + TargetMonthText, 6),
        TRY_CONVERT(date, '01-' + TargetMonthText, 106),
        TRY_CONVERT(date, TargetMonthText)
    ) AS TargetDate
    FROM normalized
)
SELECT
    DATEFROMPARTS(YEAR(TargetDate), MONTH(TargetDate), 1) AS TargetMonth,
    UPPER(LEFT(Category,1)) + LOWER(SUBSTRING(Category,2,199)) AS Category,
    TargetAmount
FROM parsed
WHERE TargetDate IS NOT NULL AND Category IS NOT NULL AND TargetAmount IS NOT NULL;
GO

/* One row per imported order-detail row, joined to the cleaned order header.
   Keep negative profit: it is a valid business outcome, not a bad row. */
CREATE VIEW dbo.vw_SalesPerformance AS
WITH detail_text AS (
    SELECT
        NULLIF(LTRIM(RTRIM([Order ID])), '') AS OrderID,
        TRY_CONVERT(decimal(18,2), NULLIF(REPLACE(REPLACE(LTRIM(RTRIM([Amount])), ',', ''), '₹', ''), '')) AS SalesAmount,
        TRY_CONVERT(decimal(18,2), NULLIF(REPLACE(REPLACE(LTRIM(RTRIM([Profit])), ',', ''), '₹', ''), '')) AS ProfitAmount,
        TRY_CONVERT(int, NULLIF(REPLACE(LTRIM(RTRIM([Quantity])), ',', ''), '')) AS Quantity,
        NULLIF(LTRIM(RTRIM([Category])), '') AS Category,
        NULLIF(LTRIM(RTRIM([Sub-Category])), '') AS SubCategory
    FROM dbo.RawOrderDetails
), detail_clean AS (
    SELECT *
    FROM detail_text
    WHERE OrderID IS NOT NULL
      AND SalesAmount IS NOT NULL
      AND ProfitAmount IS NOT NULL
      AND Quantity IS NOT NULL
      AND Category IS NOT NULL
      AND SubCategory IS NOT NULL
)
SELECT
    d.OrderID,
    o.OrderDate,
    DATEFROMPARTS(YEAR(o.OrderDate), MONTH(o.OrderDate), 1) AS OrderMonth,
    o.CustomerName,
    o.StateName,
    o.City,
    UPPER(LEFT(d.Category,1)) + LOWER(SUBSTRING(d.Category,2,199)) AS Category,
    UPPER(LEFT(d.SubCategory,1)) + LOWER(SUBSTRING(d.SubCategory,2,199)) AS SubCategory,
    d.Quantity,
    d.SalesAmount,
    d.ProfitAmount,
    CAST(d.ProfitAmount / NULLIF(d.SalesAmount,0) AS decimal(18,4)) AS ProfitMargin
FROM detail_clean d
INNER JOIN dbo.vw_OrdersClean o ON o.OrderID = d.OrderID;
GO

/* Data-quality and reconciliation checks. Run after importing the Kaggle files. */
SELECT 'Raw order rows' AS CheckName, COUNT_BIG(*) AS CheckValue FROM dbo.RawOrders
UNION ALL SELECT 'Clean distinct orders', COUNT_BIG(*) FROM dbo.vw_OrdersClean
UNION ALL SELECT 'Raw order-detail rows', COUNT_BIG(*) FROM dbo.RawOrderDetails
UNION ALL SELECT 'Clean joined detail rows', COUNT_BIG(*) FROM dbo.vw_SalesPerformance
UNION ALL SELECT 'Raw target rows', COUNT_BIG(*) FROM dbo.RawSalesTarget
UNION ALL SELECT 'Clean target rows', COUNT_BIG(*) FROM dbo.vw_SalesTargets;
GO

/* Business analysis queries: use these results to write the final recommendation. */
-- Overall sales, profit, margin, order count, and units
SELECT SUM(SalesAmount) AS TotalSales, SUM(ProfitAmount) AS TotalProfit,
       SUM(ProfitAmount)/NULLIF(SUM(SalesAmount),0) AS ProfitMargin,
       COUNT(DISTINCT OrderID) AS Orders, SUM(Quantity) AS Units
FROM dbo.vw_SalesPerformance;
GO
-- Monthly and category performance vs target
WITH actuals AS (
    SELECT OrderMonth, Category, SUM(SalesAmount) AS ActualSales,
           SUM(ProfitAmount) AS Profit, SUM(Quantity) AS Units
    FROM dbo.vw_SalesPerformance
    GROUP BY OrderMonth, Category
)
SELECT COALESCE(a.OrderMonth,t.TargetMonth) AS MonthStart,
       COALESCE(a.Category,t.Category) AS Category,
       a.ActualSales, a.Profit, t.TargetAmount,
       a.ActualSales - t.TargetAmount AS Variance,
       a.ActualSales / NULLIF(t.TargetAmount,0) AS TargetAttainment
FROM actuals a
FULL OUTER JOIN dbo.vw_SalesTargets t
  ON t.TargetMonth=a.OrderMonth AND t.Category=a.Category
ORDER BY MonthStart, Category;
GO
-- Low or negative margin product lines
SELECT Category, SubCategory, SUM(SalesAmount) AS Sales,
       SUM(ProfitAmount) AS Profit,
       SUM(ProfitAmount)/NULLIF(SUM(SalesAmount),0) AS Margin
FROM dbo.vw_SalesPerformance
GROUP BY Category, SubCategory
ORDER BY Margin ASC;
GO
-- State comparison
SELECT StateName, COUNT(DISTINCT OrderID) AS Orders,
       SUM(SalesAmount) AS Sales, SUM(ProfitAmount) AS Profit,
       SUM(ProfitAmount)/NULLIF(SUM(SalesAmount),0) AS Margin
FROM dbo.vw_SalesPerformance
GROUP BY StateName
ORDER BY Profit DESC;
GO
-- Surface location mapping inconsistencies; review before merging aliases.
SELECT City, COUNT(DISTINCT StateName) AS StateCount,
       STRING_AGG(StateName, ', ') AS StateNames
FROM dbo.vw_OrdersClean
GROUP BY City
HAVING COUNT(DISTINCT StateName)>1;
GO



