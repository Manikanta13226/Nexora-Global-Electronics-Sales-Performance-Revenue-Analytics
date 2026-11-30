--- Start Gold layer development -----
--- Verify Gold schema
SELECT *
FROM sys.schemas
WHERE name = 'gold';


--Understand Silver Customers
SELECT TOP 10 *
FROM silver.Customers;

--- Calculate customer age
SELECT
    CustomerKey,
    Name,
    Birthday,

    DATEDIFF(YEAR, Birthday, '2021-02-20')
    -
    CASE
        WHEN DATEADD(
            YEAR,
            DATEDIFF(YEAR, Birthday, '2021-02-20'),
            Birthday
        ) > '2021-02-20'
        THEN 1
        ELSE 0
    END AS CustomerAge

FROM silver.Customers;

--- Create customer age groups
--- Create Gold Customer Dimension view
CREATE OR ALTER VIEW gold.Dim_Customers AS

WITH CustomerAge AS
(
    SELECT
        CustomerKey,
        Name AS CustomerName,
        Gender,
        City,
        StateCode,
        State,
        ZipCode,
        Country,
        Continent,
        Birthday,

        DATEDIFF(YEAR, Birthday, '2021-02-20')
        -
        CASE
            WHEN DATEADD(
                YEAR,
                DATEDIFF(YEAR, Birthday, '2021-02-20'),
                Birthday
            ) > '2021-02-20'
            THEN 1
            ELSE 0
        END AS Age

    FROM silver.Customers
)

SELECT
    CustomerKey,
    CustomerName,
    Gender,
    City,
    StateCode,
    State,
    ZipCode,
    Country,
    Continent,
    Birthday,
    Age,

    CASE
        WHEN Age IS NULL OR Age < 0 THEN 'Unknown'
        WHEN Age < 18 THEN 'Under 18'
        WHEN Age <= 25 THEN '18-25'
        WHEN Age <= 35 THEN '26-35'
        WHEN Age <= 45 THEN '36-45'
        WHEN Age <= 55 THEN '46-55'
        WHEN Age <= 65 THEN '56-65'
        ELSE '66+'
    END AS AgeGroup,

    CASE
        WHEN Age IS NULL OR Age < 0 THEN 8
        WHEN Age < 18 THEN 1
        WHEN Age <= 25 THEN 2
        WHEN Age <= 35 THEN 3
        WHEN Age <= 45 THEN 4
        WHEN Age <= 55 THEN 5
        WHEN Age <= 65 THEN 6
        ELSE 7
    END AS AgeGroupSort

FROM CustomerAge;
GO

--- Verify the created view
SELECT TOP 10 *
FROM gold.Dim_Customers;

---Validate total records
SELECT COUNT(*) AS TotalCustomers
FROM gold.Dim_Customers;

---- Understand Silver Products ----
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'silver'
  AND TABLE_NAME = 'Products'
ORDER BY ORDINAL_POSITION;

SELECT TOP 10 *
FROM silver.Products;

--- Calculate unit profit and profit margin
SELECT
    ProductKey,
    ProductName,
    UnitCostUSD,
    UnitPriceUSD,

    UnitPriceUSD - UnitCostUSD AS UnitProfitUSD,

    ROUND(
        (UnitPriceUSD - UnitCostUSD) * 100.0
        / NULLIF(UnitPriceUSD, 0),
        2
    ) AS ProfitMarginPct

FROM silver.Products;


----- Create Gold Product Dimension -----
CREATE OR ALTER VIEW gold.Dim_Products AS

SELECT
    ProductKey,
    ProductName,
    Brand,
    Color,
    CategoryKey,
    Category,
    SubcategoryKey,
    Subcategory,
    UnitCostUSD,
    UnitPriceUSD,

    -- Unit Profit
    CAST(
        UnitPriceUSD - UnitCostUSD
        AS DECIMAL(18,2)
    ) AS UnitProfitUSD,

    -- Profit Margin
    CAST(
        (UnitPriceUSD - UnitCostUSD) * 100.0
        / NULLIF(UnitPriceUSD, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct,

    -- Price Segmentation
    CASE
        WHEN UnitPriceUSD IS NULL
          OR UnitPriceUSD <= 0 THEN 'Unknown'
        WHEN UnitPriceUSD < 100 THEN 'Budget'
        WHEN UnitPriceUSD < 500 THEN 'Mid-Range'
        WHEN UnitPriceUSD < 1000 THEN 'Premium'
        ELSE 'Luxury'
    END AS PriceSegment,

    -- Price Segment Sorting
    CASE
        WHEN UnitPriceUSD IS NULL
          OR UnitPriceUSD <= 0 THEN 5
        WHEN UnitPriceUSD < 100 THEN 1
        WHEN UnitPriceUSD < 500 THEN 2
        WHEN UnitPriceUSD < 1000 THEN 3
        ELSE 4
    END AS PriceSegmentSort

FROM silver.Products;
GO

--- Gold Product Dimension validation
--- Verify created view
SELECT TOP 10 *
FROM gold.Dim_Products;

---Record count reconciliation
SELECT 'Silver' AS Layer,
       COUNT(*) AS TotalProducts
FROM silver.Products

UNION ALL

SELECT 'Gold', COUNT(*)
FROM gold.Dim_Products;

---Duplicate product keys
SELECT
    ProductKey,
    COUNT(*) AS DuplicateCount
FROM gold.Dim_Products
GROUP BY ProductKey
HAVING COUNT(*) > 1;

---Invalid product prices and costs
SELECT *
FROM gold.Dim_Products
WHERE UnitPriceUSD <= 0
   OR UnitCostUSD < 0
   OR UnitPriceUSD IS NULL
   OR UnitCostUSD IS NULL;

-- Loss-making products
SELECT
    ProductKey,
    ProductName,
    UnitCostUSD,
    UnitPriceUSD,
    UnitProfitUSD,
    ProfitMarginPct
FROM gold.Dim_Products
WHERE UnitProfitUSD < 0;

---Price segment distribution
SELECT
    PriceSegment,
    PriceSegmentSort,
    COUNT(*) AS TotalProducts,
    AVG(UnitPriceUSD) AS AveragePrice
FROM gold.Dim_Products
GROUP BY PriceSegment, PriceSegmentSort
ORDER BY PriceSegmentSort;

--Category distribution
SELECT
    Category,
    COUNT(*) AS TotalProducts,
    AVG(UnitPriceUSD) AS AveragePrice,
    AVG(ProfitMarginPct) AS AvgProductMargin
FROM gold.Dim_Products
GROUP BY Category
ORDER BY TotalProducts DESC;

---Brand distribution
SELECT
    Brand,
    COUNT(*) AS TotalProducts
FROM gold.Dim_Products
GROUP BY Brand
ORDER BY TotalProducts DESC;

---Top 10 products by unit profit
SELECT TOP 10
    ProductName,
    Brand,
    Category,
    UnitPriceUSD,
    UnitCostUSD,
    UnitProfitUSD,
    ProfitMarginPct
FROM gold.Dim_Products
ORDER BY UnitProfitUSD DESC;

----- First, verify the Silver column names.---
SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'silver'
  AND TABLE_NAME = 'Stores'
ORDER BY ORDINAL_POSITION;

SELECT TOP 10 *
FROM silver.Stores;

--Create Gold Store Dimension
CREATE OR ALTER VIEW gold.Dim_Stores AS

SELECT
    StoreKey,

    -- Store identification
    CASE
        WHEN StoreKey = 0 THEN 'Online Store'
        ELSE CONCAT(State, ' - Store ', StoreKey)
    END AS StoreName,

    Country,
    State,
    StoreType,
    SquareMeters,
    OpenDate,

    -- Store opening year
    YEAR(OpenDate) AS OpenYear,

    -- Store age in completed years
    CASE
        WHEN OpenDate IS NULL
          OR OpenDate > '20210220' THEN NULL

        ELSE DATEDIFF(YEAR, OpenDate, '20210220')
        -
        CASE
            WHEN DATEADD(
                YEAR,
                DATEDIFF(YEAR, OpenDate, '20210220'),
                OpenDate
            ) > '20210220'
            THEN 1
            ELSE 0
        END
    END AS StoreAge,

    -- Store size segmentation
    CASE
        WHEN StoreType = 'Online' THEN 'Not Applicable'
        WHEN SquareMeters IS NULL
          OR SquareMeters <= 0 THEN 'Unknown'
        WHEN SquareMeters < 500 THEN 'Small'
        WHEN SquareMeters < 1000 THEN 'Medium'
        WHEN SquareMeters < 1500 THEN 'Large'
        ELSE 'Extra Large'
    END AS StoreSize,

    -- Store size sorting
    CASE
        WHEN StoreType = 'Online' THEN 5
        WHEN SquareMeters IS NULL
          OR SquareMeters <= 0 THEN 6
        WHEN SquareMeters < 500 THEN 1
        WHEN SquareMeters < 1000 THEN 2
        WHEN SquareMeters < 1500 THEN 3
        ELSE 4
    END AS StoreSizeSort

FROM silver.Stores;
GO

---- Gold Store Dimension validation----
SELECT TOP 10 *
FROM gold.Dim_Stores;

--Record count reconciliation
SELECT
    'Silver' AS Layer,
    COUNT(*) AS TotalStores
FROM silver.Stores

UNION ALL

SELECT
    'Gold',
    COUNT(*)
FROM gold.Dim_Stores;

---Duplicate store keys
SELECT
    StoreKey,
    COUNT(*) AS DuplicateCount
FROM gold.Dim_Stores
GROUP BY StoreKey
HAVING COUNT(*) > 1;

---Store type distribution
SELECT
    StoreType,
    COUNT(*) AS TotalStores
FROM gold.Dim_Stores
GROUP BY StoreType;

--Validate online store
SELECT *
FROM gold.Dim_Stores
WHERE StoreType = 'Online';

---Store age validation
SELECT
    MIN(StoreAge) AS MinimumAge,
    MAX(StoreAge) AS MaximumAge,
    AVG(CAST(StoreAge AS DECIMAL(10,2)))
        AS AverageAge
FROM gold.Dim_Stores
WHERE StoreType = 'Physical';

SELECT *
FROM gold.Dim_Stores
WHERE OpenDate IS NULL
   OR OpenDate > '20210220'
   OR StoreAge < 0;

--Country-wise store distribution
SELECT
    Country,
    COUNT(*) AS TotalStores,
    SUM(SquareMeters) AS TotalStoreArea,
    AVG(SquareMeters) AS AverageStoreArea
FROM gold.Dim_Stores
WHERE StoreType = 'Physical'
GROUP BY Country
ORDER BY TotalStores DESC;

--Sales referential integrity
SELECT
    s.StoreKey,
    COUNT(*) AS MissingRecords
FROM silver.Sales s
LEFT JOIN gold.Dim_Stores d
    ON s.StoreKey = d.StoreKey
WHERE d.StoreKey IS NULL
GROUP BY s.StoreKey;


---- Understand the sales date range ----
SELECT
    MIN(OrderDate) AS FirstOrderDate,
    MAX(OrderDate) AS LastOrderDate,
    MIN(DeliveryDate) AS FirstDeliveryDate,
    MAX(DeliveryDate) AS LastDeliveryDate
FROM silver.Sales;

--- Create Gold Date Dimension
CREATE OR ALTER VIEW gold.Dim_Date AS

WITH DateRange AS
(
    SELECT
        DATEFROMPARTS(
            YEAR(MIN(SalesDate)), 1, 1
        ) AS StartDate,

        DATEFROMPARTS(
            YEAR(MAX(SalesDate)), 12, 31
        ) AS EndDate

    FROM
    (
        SELECT OrderDate AS SalesDate
        FROM silver.Sales

        UNION ALL

        SELECT DeliveryDate
        FROM silver.Sales
        WHERE DeliveryDate IS NOT NULL
    ) AS AllDates
),

Calendar AS
(
    SELECT
        DATEADD(
            DAY, gs.value, dr.StartDate
        ) AS CalendarDate

    FROM DateRange dr

    CROSS APPLY GENERATE_SERIES(
        0,
        DATEDIFF(DAY, dr.StartDate, dr.EndDate),
        1
    ) gs
),

DateAttributes AS
(
    SELECT
        CalendarDate,

        -- Monday = 1, Sunday = 7
        (
            (DATEDIFF(
                DAY, '19000101', CalendarDate
            ) % 7 + 7) % 7
        ) + 1 AS DayOfWeek

    FROM Calendar
)

SELECT
    -- Date identification
    CONVERT(
        INT,
        CONVERT(CHAR(8), CalendarDate, 112)
    ) AS DateKey,

    CalendarDate AS [Date],

    -- Year attributes
    YEAR(CalendarDate) AS [Year],

    -- Quarter attributes
    DATEPART(QUARTER, CalendarDate) AS [Quarter],

    CONCAT(
        'Q', DATEPART(QUARTER, CalendarDate)
    ) AS QuarterName,

    CONCAT(
        YEAR(CalendarDate),
        '-Q',
        DATEPART(QUARTER, CalendarDate)
    ) AS YearQuarter,

    -- Month attributes
    MONTH(CalendarDate) AS MonthNumber,

    DATENAME(MONTH, CalendarDate) AS MonthName,

    LEFT(
        DATENAME(MONTH, CalendarDate), 3
    ) AS MonthShortName,

    CONVERT(
        CHAR(7), CalendarDate, 120
    ) AS YearMonth,

    YEAR(CalendarDate) * 100
        + MONTH(CalendarDate) AS YearMonthSort,

    -- Day attributes
    DAY(CalendarDate) AS [Day],

    DayOfWeek,

    DATENAME(WEEKDAY, CalendarDate) AS DayName,

    DATEPART(ISO_WEEK, CalendarDate) AS WeekOfYear,

    -- Weekend identification
    CASE
        WHEN DayOfWeek IN (6, 7) THEN 1
        ELSE 0
    END AS IsWeekend,

    CASE
        WHEN DayOfWeek IN (6, 7) THEN 'Weekend'
        ELSE 'Weekday'
    END AS DayType,

    -- Month boundaries
    DATEFROMPARTS(
        YEAR(CalendarDate),
        MONTH(CalendarDate),
        1
    ) AS MonthStartDate,

    EOMONTH(CalendarDate) AS MonthEndDate

FROM DateAttributes;
GO

---- Gold Date Dimension validation---
SELECT TOP 20 *
FROM gold.Dim_Date
ORDER BY [Date];

---Validate total records and date range
SELECT
    COUNT(*) AS TotalDates,
    MIN([Date]) AS FirstDate,
    MAX([Date]) AS LastDate
FROM gold.Dim_Date;

-- Check duplicate dates
SELECT
    [Date],
    COUNT(*) AS DuplicateCount
FROM gold.Dim_Date
GROUP BY [Date]
HAVING COUNT(*) > 1;

--- Check missing calendar dates
SELECT
    COUNT(*) AS ActualDates,

    DATEDIFF(
        DAY, MIN([Date]), MAX([Date])
    ) + 1 AS ExpectedDates,

    DATEDIFF(
        DAY, MIN([Date]), MAX([Date])
    ) + 1 - COUNT(*) AS MissingDates

FROM gold.Dim_Date;

--- Year-wise date distribution
SELECT
    [Year],
    COUNT(*) AS TotalDays
FROM gold.Dim_Date
GROUP BY [Year]
ORDER BY [Year];

--- Month-wise date distribution
SELECT
    [Year],
    MonthNumber,
    MonthName,
    COUNT(*) AS TotalDays
FROM gold.Dim_Date
GROUP BY [Year], MonthNumber, MonthName
ORDER BY [Year], MonthNumber;

--- Weekday and weekend validation
SELECT
    DayType,
    COUNT(*) AS TotalDays
FROM gold.Dim_Date
GROUP BY DayType;

--Validate day sorting
SELECT DISTINCT
    DayOfWeek,
    DayName
FROM gold.Dim_Date
ORDER BY DayOfWeek;

---Sales order date referential integrity
SELECT
    s.OrderDate,
    COUNT(*) AS MissingRecords
FROM silver.Sales s

LEFT JOIN gold.Dim_Date d
    ON s.OrderDate = d.[Date]

WHERE d.[Date] IS NULL
GROUP BY s.OrderDate;

----- Check missing products----
SELECT COUNT(*) AS MissingProducts
FROM silver.Sales s
LEFT JOIN gold.Dim_Products p
    ON s.ProductKey = p.ProductKey
WHERE p.ProductKey IS NULL;

----Check missing exchange rates---
SELECT COUNT(*) AS MissingExchangeRates
FROM silver.Sales s
LEFT JOIN silver.Exchange_Rates e
    ON s.OrderDate = e.ExchangeDate
    AND s.CurrencyCode = e.CurrencyCode
WHERE e.ExchangeDate IS NULL;

----- Preview joined data---
SELECT TOP 20
    s.OrderNumber,
    s.LineItem,
    s.OrderDate,
    s.ProductKey,
    s.Quantity,
    p.UnitPriceUSD,
    p.UnitCostUSD,
    s.CurrencyCode,
    e.ExchangeRate

FROM silver.Sales s

LEFT JOIN gold.Dim_Products p
    ON s.ProductKey = p.ProductKey

LEFT JOIN silver.Exchange_Rates e
    ON s.OrderDate = e.ExchangeDate
    AND s.CurrencyCode = e.CurrencyCode;

    --- Create Gold Fact Sales view ------
    CREATE OR ALTER VIEW gold.Fact_Sales AS

WITH SalesCalculation AS
(
    SELECT
        -- Transaction identification
        s.OrderNumber,
        s.LineItem,

        -- Date information
        s.OrderDate,
        s.DeliveryDate,

        -- Foreign keys
        s.CustomerKey,
        s.ProductKey,
        s.StoreKey,

        -- Transaction details
        s.Quantity,
        s.CurrencyCode,
        e.ExchangeRate,

        -- Product price and cost
        p.UnitPriceUSD,
        p.UnitCostUSD,

        -- Revenue calculation
        CAST(
            s.Quantity * p.UnitPriceUSD
            AS DECIMAL(18,2)
        ) AS RevenueUSD,

        -- Cost calculation
        CAST(
            s.Quantity * p.UnitCostUSD
            AS DECIMAL(18,2)
        ) AS CostUSD,

        -- Delivery duration
        CASE
            WHEN s.DeliveryDate IS NULL THEN NULL
            WHEN s.DeliveryDate < s.OrderDate THEN NULL
            ELSE DATEDIFF(
                DAY,
                s.OrderDate,
                s.DeliveryDate
            )
        END AS DeliveryDays

    FROM silver.Sales s

    LEFT JOIN gold.Dim_Products p
        ON s.ProductKey = p.ProductKey

    LEFT JOIN silver.Exchange_Rates e
        ON s.OrderDate = e.ExchangeDate
        AND s.CurrencyCode = e.CurrencyCode
)

SELECT
    OrderNumber,
    LineItem,
    OrderDate,
    DeliveryDate,
    CustomerKey,
    ProductKey,
    StoreKey,
    Quantity,
    CurrencyCode,
    ExchangeRate,
    UnitPriceUSD,
    UnitCostUSD,
    RevenueUSD,
    CostUSD,

    -- Gross profit
    CAST(
        RevenueUSD - CostUSD
        AS DECIMAL(18,2)
    ) AS GrossProfitUSD,

    -- Gross profit margin
    CAST(
        (RevenueUSD - CostUSD) * 100.0
        / NULLIF(RevenueUSD, 0)
        AS DECIMAL(10,2)
    ) AS GrossProfitMarginPct,

    DeliveryDays

FROM SalesCalculation;
GO

---- Fact Sales data quality validation ----
SELECT TOP 20 *
FROM gold.Fact_Sales;

---- Record count reconciliation
SELECT
    'Silver' AS Layer,
    COUNT(*) AS TotalRecords
FROM silver.Sales

UNION ALL

SELECT
    'Gold',
    COUNT(*)
FROM gold.Fact_Sales;

----- Dimension referential integrity ---
SELECT
    SUM(CASE WHEN c.CustomerKey IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomers,

    SUM(CASE WHEN p.ProductKey IS NULL
        THEN 1 ELSE 0 END) AS MissingProducts,

    SUM(CASE WHEN st.StoreKey IS NULL
        THEN 1 ELSE 0 END) AS MissingStores,

    SUM(CASE WHEN d.[Date] IS NULL
        THEN 1 ELSE 0 END) AS MissingOrderDates

FROM gold.Fact_Sales f

LEFT JOIN gold.Dim_Customers c
    ON f.CustomerKey = c.CustomerKey

LEFT JOIN gold.Dim_Products p
    ON f.ProductKey = p.ProductKey

LEFT JOIN gold.Dim_Stores st
    ON f.StoreKey = st.StoreKey

LEFT JOIN gold.Dim_Date d
    ON f.OrderDate = d.[Date];

    ----- KPI 1: Overall business performance ----
    SELECT
    SUM(RevenueUSD) AS TotalRevenue,

    SUM(CostUSD) AS TotalCost,

    SUM(GrossProfitUSD) AS TotalGrossProfit,

    CAST(
        SUM(GrossProfitUSD) * 100.0
        / NULLIF(SUM(RevenueUSD), 0)
        AS DECIMAL(10,2)
    ) AS GrossProfitMarginPct,

    COUNT(DISTINCT OrderNumber) AS TotalOrders,

    SUM(Quantity) AS TotalUnitsSold,

    COUNT(DISTINCT CustomerKey) AS TotalCustomers,

    CAST(
        SUM(RevenueUSD)
        / NULLIF(COUNT(DISTINCT OrderNumber), 0)
        AS DECIMAL(18,2)
    ) AS AverageOrderValue

FROM gold.Fact_Sales;


----KPI 2: Yearly sales performance----
SELECT
    d.[Year],

    SUM(f.RevenueUSD) AS TotalRevenue,

    SUM(f.CostUSD) AS TotalCost,

    SUM(f.GrossProfitUSD) AS GrossProfit,

    COUNT(DISTINCT f.OrderNumber) AS TotalOrders,

    SUM(f.Quantity) AS TotalUnitsSold

FROM gold.Fact_Sales f

JOIN gold.Dim_Date d
    ON f.OrderDate = d.[Date]

GROUP BY d.[Year]
ORDER BY d.[Year];

--- KPI 3: Category-wise revenue and profitability ----
SELECT
    p.Category,

    SUM(f.RevenueUSD) AS TotalRevenue,

    SUM(f.GrossProfitUSD) AS GrossProfit,

    SUM(f.Quantity) AS UnitsSold,

    CAST(
        SUM(f.GrossProfitUSD) * 100.0
        / NULLIF(SUM(f.RevenueUSD), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct

FROM gold.Fact_Sales f

JOIN gold.Dim_Products p
    ON f.ProductKey = p.ProductKey

GROUP BY p.Category
ORDER BY TotalRevenue DESC;

--- KPI 4: Online vs physical store performance
SELECT
    s.StoreType,

    SUM(f.RevenueUSD) AS TotalRevenue,

    SUM(f.GrossProfitUSD) AS GrossProfit,

    COUNT(DISTINCT f.OrderNumber) AS TotalOrders,

    SUM(f.Quantity) AS UnitsSold

FROM gold.Fact_Sales f

JOIN gold.Dim_Stores s
    ON f.StoreKey = s.StoreKey

GROUP BY s.StoreType;

---KPI 5: Top 10 products by revenue

SELECT TOP 10
    p.ProductKey,
    p.ProductName,
    p.Brand,
    p.Category,

    SUM(f.Quantity) AS UnitsSold,

    SUM(f.RevenueUSD) AS TotalRevenue,

    SUM(f.GrossProfitUSD) AS GrossProfit

FROM gold.Fact_Sales f

JOIN gold.Dim_Products p
    ON f.ProductKey = p.ProductKey

GROUP BY
    p.ProductKey,
    p.ProductName,
    p.Brand,
    p.Category

ORDER BY TotalRevenue DESC;

--- KPI 6: Country-wise customer sales
SELECT
    c.Country,

    COUNT(DISTINCT f.CustomerKey) AS TotalCustomers,

    COUNT(DISTINCT f.OrderNumber) AS TotalOrders,

    SUM(f.RevenueUSD) AS TotalRevenue,

    SUM(f.GrossProfitUSD) AS GrossProfit

FROM gold.Fact_Sales f

JOIN gold.Dim_Customers c
    ON f.CustomerKey = c.CustomerKey

GROUP BY c.Country
ORDER BY TotalRevenue DESC;

-- KPI 7: Store revenue per square meter
SELECT
    s.StoreKey,
    s.StoreName,
    s.Country,
    s.SquareMeters,

    SUM(f.RevenueUSD) AS TotalRevenue,

    CAST(
        SUM(f.RevenueUSD)
        / NULLIF(s.SquareMeters, 0)
        AS DECIMAL(18,2)
    ) AS RevenuePerSquareMeter

FROM gold.Fact_Sales f

JOIN gold.Dim_Stores s
    ON f.StoreKey = s.StoreKey

WHERE s.StoreType = 'Physical'

GROUP BY
    s.StoreKey,
    s.StoreName,
    s.Country,
    s.SquareMeters

ORDER BY RevenuePerSquareMeter DESC;

--- Final Gold layer reconciliation
SELECT 'Dim_Customers' AS ViewName,
       COUNT(*) AS TotalRecords
FROM gold.Dim_Customers

UNION ALL

SELECT 'Dim_Products', COUNT(*)
FROM gold.Dim_Products

UNION ALL

SELECT 'Dim_Stores', COUNT(*)
FROM gold.Dim_Stores

UNION ALL

SELECT 'Dim_Date', COUNT(*)
FROM gold.Dim_Date

UNION ALL

SELECT 'Fact_Sales', COUNT(*)
FROM gold.Fact_Sales;

