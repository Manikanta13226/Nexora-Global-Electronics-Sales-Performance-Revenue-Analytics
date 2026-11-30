USE GlobalElectronicsDB;
GO

SELECT name AS SchemaName
FROM sys.schemas
WHERE name IN ('bronze', 'silver', 'gold');

--- Create Silver and Gold schemas
IF SCHEMA_ID('silver') IS NULL
    EXEC('CREATE SCHEMA silver');
GO

IF SCHEMA_ID('gold') IS NULL
    EXEC('CREATE SCHEMA gold');
GO

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bronze'
ORDER BY TABLE_NAME, ORDINAL_POSITION;


--Start with the Customers table
-- Data understanding
SELECT TOP 10 *
FROM bronze.Customers;

--Check duplicate customer keys
SELECT
    CustomerKey,
    COUNT(*) AS Duplicate_Count
FROM bronze.Customers
GROUP BY CustomerKey
HAVING COUNT(*) > 1;

-- Check NULL values
SELECT *
FROM bronze.Customers
WHERE CustomerKey IS NULL
   OR Name IS NULL
   OR Gender IS NULL
   OR Country IS NULL
   OR Birthday IS NULL;
--Check unwanted spaces
SELECT *
FROM bronze.Customers
WHERE DATALENGTH(Name) <> DATALENGTH(TRIM(Name))
   OR DATALENGTH(City) <> DATALENGTH(TRIM(City))
   OR DATALENGTH(Country) <> DATALENGTH(TRIM(Country));
-- Check birthday format
SELECT TOP 20 Birthday
FROM bronze.Customers;

--Check inconsistent gender values
SELECT 
    Gender,
    COUNT(*) AS Total_Customers
FROM bronze.Customers
GROUP BY Gender;

--Check country values
SELECT
    Country,
    COUNT(*) AS Total_Customers
FROM bronze.Customers
GROUP BY Country
ORDER BY Total_Customers DESC;


SELECT *
FROM bronze.Customers
WHERE TRY_CONVERT(INT, CustomerKey) IS NULL
   OR TRY_CONVERT(DATE, Birthday, 101) IS NULL;

SELECT
    CustomerKey,
    Name,
    Birthday
FROM bronze.Customers
WHERE TRY_CONVERT(DATE, Birthday, 101) IS NULL;


SELECT
    CustomerKey,
    Birthday AS Original_Date,
    TRY_CONVERT(DATE, Birthday, 101) AS US_Format,
    TRY_CONVERT(DATE, Birthday, 103) AS UK_Format,
    TRY_CONVERT(DATE, Birthday, 23) AS ISO_Format
FROM bronze.Customers
WHERE TRY_CONVERT(DATE, Birthday, 101) IS NULL;

SELECT
    CustomerKey,
    Birthday AS OriginalBirthday,
    CONVERT(
        DATE,
        TRIM(REPLACE(Birthday, CHAR(13), '')),
        101
    ) AS CleanedBirthday
FROM bronze.Customers
ORDER BY CustomerKey;

SELECT
    CustomerKey,
    Birthday AS OriginalBirthday,
    TRY_CONVERT(
        DATE,
        TRIM(
            REPLACE(
                REPLACE(
                    REPLACE(
                        REPLACE(Birthday, CHAR(13), ''),
                        CHAR(10), ''),
                    CHAR(9), ''),
                NCHAR(160), '')
        ),
        101
    ) AS CleanedBirthday
FROM bronze.Customers;


WITH CleanedCustomers AS
(
    SELECT
        CustomerKey,
        Birthday,
        TRY_CONVERT(
            DATE,
            TRIM(
                REPLACE(
                    REPLACE(
                        REPLACE(
                            REPLACE(Birthday, CHAR(13), ''),
                            CHAR(10), ''),
                        CHAR(9), ''),
                    NCHAR(160), '')
            ),
            101
        ) AS CleanedBirthday
    FROM bronze.Customers
)
SELECT *
FROM CleanedCustomers
WHERE CleanedBirthday IS NULL;



--Check cleaned data
SELECT TOP 10 *
FROM silver.Customers;

-- Final data quality validation
SELECT *
FROM silver.Customers
WHERE Birthday IS NULL
   OR CustomerKey IS NULL;

   -- Data profiling and quality checks for Product table--
   -- Understand the raw data
   SELECT TOP 10 *
FROM bronze.Products;

-- Check total records
SELECT COUNT(*) AS TotalProducts
FROM bronze.Products;

--Check duplicate product keys
SELECT
    ProductKey,
    COUNT(*) AS DuplicateCount
FROM bronze.Products
GROUP BY ProductKey
HAVING COUNT(*) > 1;

--Check NULL and empty values
SELECT *
FROM bronze.Products
WHERE ProductKey IS NULL
   OR NULLIF(TRIM([Product Name]), '') IS NULL
   OR NULLIF(TRIM(Brand), '') IS NULL
   OR NULLIF(TRIM(Color), '') IS NULL
   OR NULLIF(TRIM([Unit Cost USD]), '') IS NULL
   OR NULLIF(TRIM([Unit Price USD]), '') IS NULL
   OR SubcategoryKey IS NULL
   OR NULLIF(TRIM(Subcategory), '') IS NULL
   OR CategoryKey IS NULL
   OR NULLIF(TRIM(Category), '') IS NULL;

   -- Check unwanted spaces
   SELECT *
FROM bronze.Products
WHERE DATALENGTH([Product Name]) 
      <> DATALENGTH(TRIM([Product Name]))
   OR DATALENGTH(Brand) 
      <> DATALENGTH(TRIM(Brand))
   OR DATALENGTH(Color) 
      <> DATALENGTH(TRIM(Color))
   OR DATALENGTH(Category) 
      <> DATALENGTH(TRIM(Category))
   OR DATALENGTH(Subcategory) 
      <> DATALENGTH(TRIM(Subcategory));

      --Check hidden carriage return characters
      SELECT ProductKey, Category
FROM bronze.Products
WHERE CHARINDEX(CHAR(13), Category) > 0
   OR CHARINDEX(CHAR(10), Category) > 0
   OR CHARINDEX(CHAR(9), Category) > 0;

   --Understand unit cost and unit price
   SELECT TOP 20
    ProductKey,
    [Unit Cost USD],
    [Unit Price USD]
FROM bronze.Products;

--Check price conversion issues
SELECT
    ProductKey,
    [Unit Cost USD],
    [Unit Price USD]
FROM bronze.Products
WHERE TRY_CONVERT(
    DECIMAL(18,2),
    NULLIF(TRIM(REPLACE(REPLACE(
        [Unit Cost USD], '$', ''), ',', '')), '')
) IS NULL
OR TRY_CONVERT(
    DECIMAL(18,2),
    NULLIF(TRIM(REPLACE(REPLACE(
        [Unit Price USD], '$', ''), ',', '')), '')
) IS NULL;

-- Check category distribution
SELECT
    Category,
    COUNT(*) AS TotalProducts
FROM bronze.Products
GROUP BY Category
ORDER BY TotalProducts DESC;

--Check brand distribution
SELECT
    Brand,
    COUNT(*) AS TotalProducts
FROM bronze.Products
GROUP BY Brand
ORDER BY TotalProducts DESC;

--Check category and subcategory mapping
SELECT
    Category,
    COUNT(DISTINCT Subcategory) AS TotalSubcategories,
    COUNT(*) AS TotalProducts
FROM bronze.Products
GROUP BY Category
ORDER BY TotalProducts DESC;

-- Identify hidden characters in Category
SELECT
    ProductKey,
    Category,
    UNICODE(RIGHT(Category, 1)) AS LastCharacterCode
FROM bronze.Products
WHERE CHARINDEX(CHAR(13), Category) > 0
   OR CHARINDEX(CHAR(10), Category) > 0
   OR CHARINDEX(CHAR(9), Category) > 0;

   --Clean the Category column
   SELECT
    ProductKey,
    Category AS OriginalCategory,
    TRIM(
        REPLACE(
            REPLACE(
                REPLACE(Category, CHAR(13), ''),
                CHAR(10), ''),
            CHAR(9), '')
    ) AS CleanedCategory
FROM bronze.Products;


---Transform Unit Cost and Unit Price
SELECT
    ProductKey,
    [Unit Cost USD] AS OriginalCost,
    [Unit Price USD] AS OriginalPrice,

    CAST(
        TRIM(REPLACE(REPLACE(
            [Unit Cost USD], '$', ''), ',', ''))
        AS DECIMAL(18,2)
    ) AS UnitCostUSD,

    CAST(
        TRIM(REPLACE(REPLACE(
            [Unit Price USD], '$', ''), ',', ''))
        AS DECIMAL(18,2)
    ) AS UnitPriceUSD

FROM bronze.Products;


WITH ProductPricing AS
(
    SELECT
        ProductKey,
        [Product Name],

        CAST(
            REPLACE(REPLACE(
                [Unit Cost USD], '$', ''), ',', '')
            AS DECIMAL(18,2)
        ) AS UnitCostUSD,

        CAST(
            REPLACE(REPLACE(
                [Unit Price USD], '$', ''), ',', '')
            AS DECIMAL(18,2)
        ) AS UnitPriceUSD

    FROM bronze.Products
)
SELECT *
FROM ProductPricing
WHERE UnitCostUSD <= 0
   OR UnitPriceUSD <= 0
   OR UnitPriceUSD < UnitCostUSD;


   -- Validate cleaned records
   SELECT TOP 10 *
FROM silver.Products;

--- Validate hidden characters
SELECT *
FROM silver.Products
WHERE CHARINDEX(CHAR(13), Category) > 0
   OR CHARINDEX(CHAR(10), Category) > 0
   OR CHARINDEX(CHAR(9), Category) > 0;

   -- Validate category distribution
   SELECT
    Category,
    COUNT(*) AS TotalProducts
FROM silver.Products
GROUP BY Category
ORDER BY TotalProducts DESC;


--- Data profiling and quality checks for Sales --
-- Understand raw data
SELECT TOP 10 *
FROM bronze.Sales;

-- Check total records
SELECT COUNT(*) AS TotalSalesRecords
FROM bronze.Sales;

-- Check duplicate records
SELECT
    [Order Number],
    [Line Item],
    COUNT(*) AS DuplicateCount
FROM bronze.Sales
GROUP BY
    [Order Number],
    [Line Item]
HAVING COUNT(*) > 1;

-- Check NULL and empty values
SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN [Order Number] IS NULL
        THEN 1 ELSE 0 END) AS MissingOrderNumber,

    SUM(CASE WHEN [Line Item] IS NULL
        THEN 1 ELSE 0 END) AS MissingLineItem,

    SUM(CASE WHEN NULLIF(TRIM([Order Date]), '') IS NULL
        THEN 1 ELSE 0 END) AS MissingOrderDate,

    SUM(CASE WHEN NULLIF(TRIM([Delivery Date]), '') IS NULL
        THEN 1 ELSE 0 END) AS MissingDeliveryDate,

    SUM(CASE WHEN CustomerKey IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomerKey,

    SUM(CASE WHEN ProductKey IS NULL
        THEN 1 ELSE 0 END) AS MissingProductKey,

    SUM(CASE WHEN StoreKey IS NULL
        THEN 1 ELSE 0 END) AS MissingStoreKey,

    SUM(CASE WHEN Quantity IS NULL
        THEN 1 ELSE 0 END) AS MissingQuantity,

    SUM(CASE WHEN NULLIF(TRIM([Currency Code]), '') IS NULL
        THEN 1 ELSE 0 END) AS MissingCurrency

FROM bronze.Sales;

--Understand date formats
SELECT TOP 60
    [Order Number],
    [Order Date],
    [Delivery Date]
FROM bronze.Sales;

-- Check date conversion issues
SELECT
    [Order Number],
    [Order Date],
    [Delivery Date]
FROM bronze.Sales
WHERE TRY_CONVERT(DATE, [Order Date], 101) IS NULL

   OR (
       NULLIF(TRIM([Delivery Date]), '') IS NOT NULL
       AND TRY_CONVERT(DATE, [Delivery Date], 101) IS NULL
   );

   -- Check hidden characters in Currency Code
   SELECT
    [Order Number],
    [Currency Code],
    UNICODE(RIGHT([Currency Code], 1))
        AS LastCharacterCode
FROM bronze.Sales
WHERE CHARINDEX(CHAR(13), [Currency Code]) > 0
   OR CHARINDEX(CHAR(10), [Currency Code]) > 0
   OR CHARINDEX(CHAR(9), [Currency Code]) > 0;

   -- Check quantity business rules
   SELECT *
FROM bronze.Sales
WHERE Quantity <= 0
   OR Quantity IS NULL;

-- Also check the quantity distribution.
SELECT
    MIN(Quantity) AS MinimumQuantity,
    MAX(Quantity) AS MaximumQuantity,
    AVG(CAST(Quantity AS DECIMAL(18,2))) AS AverageQuantity,
    SUM(CAST(Quantity AS BIGINT)) AS TotalQuantity
FROM bronze.Sales;

--Check currency distribution
SELECT
    [Currency Code],
    COUNT(*) AS TotalTransactions
FROM bronze.Sales
GROUP BY [Currency Code]
ORDER BY TotalTransactions DESC;

--Check missing customers
SELECT s.*
FROM bronze.Sales s
LEFT JOIN silver.Customers c
    ON s.CustomerKey = c.CustomerKey
WHERE c.CustomerKey IS NULL;

--Check missing products
SELECT s.*
FROM bronze.Sales s
LEFT JOIN silver.Products p
    ON s.ProductKey = p.ProductKey
WHERE p.ProductKey IS NULL;

--Check missing stores
SELECT s.*
FROM bronze.Sales s
LEFT JOIN bronze.Stores st
    ON s.StoreKey = st.StoreKey
WHERE st.StoreKey IS NULL;

--Check delivery date business rules
WITH SalesDates AS
(
    SELECT
        [Order Number],
        TRY_CONVERT(DATE, [Order Date], 101)
            AS OrderDate,
        TRY_CONVERT(
            DATE,
            NULLIF(TRIM([Delivery Date]), ''),
            101
        ) AS DeliveryDate
    FROM bronze.Sales
)
SELECT *
FROM SalesDates
WHERE DeliveryDate < OrderDate;

--Check sales date range
SELECT
    MIN(TRY_CONVERT(DATE, [Order Date], 101))
        AS FirstOrderDate,
    MAX(TRY_CONVERT(DATE, [Order Date], 101))
        AS LastOrderDate
FROM bronze.Sales;

--Check missing delivery dates by StoreKey
SELECT
    StoreKey,
    COUNT(*) AS TotalSalesRecords,

    SUM(
        CASE
            WHEN NULLIF(TRIM([Delivery Date]), '') IS NULL
            THEN 1 ELSE 0
        END
    ) AS MissingDeliveryDates,

    SUM(
        CASE
            WHEN NULLIF(TRIM([Delivery Date]), '') IS NOT NULL
            THEN 1 ELSE 0
        END
    ) AS AvailableDeliveryDates

FROM bronze.Sales
GROUP BY StoreKey
ORDER BY StoreKey;

--Check whether StoreKey 0 represents online sales
SELECT *
FROM bronze.Stores
WHERE StoreKey = 0;

---Clean the Currency Code column
SELECT
    [Order Number],
    [Currency Code] AS OriginalCurrency,

    UPPER(
        TRIM(
            REPLACE(
                REPLACE(
                    REPLACE([Currency Code], CHAR(13), ''),
                    CHAR(10), ''),
                CHAR(9), '')
        )
    ) AS CleanedCurrency

FROM bronze.Sales;

--Transform date columns
SELECT
    [Order Number],

    [Order Date] AS OriginalOrderDate,

    CONVERT(
        DATE,
        TRIM([Order Date]),
        101
    ) AS OrderDate,

    [Delivery Date] AS OriginalDeliveryDate,

    CONVERT(
        DATE,
        NULLIF(TRIM([Delivery Date]), ''),
        101
    ) AS DeliveryDate

FROM bronze.Sales;

-- Final Silver layer validation
SELECT
    'Bronze' AS Layer,
    COUNT(*) AS TotalRecords,
    SUM(CAST(Quantity AS BIGINT)) AS TotalQuantity
FROM bronze.Sales

UNION ALL

SELECT
    'Silver',
    COUNT(*),
    SUM(CAST(Quantity AS BIGINT))
FROM silver.Sales;

-- Check cleaned records
SELECT TOP 10 *
FROM silver.Sales;

--Validate missing delivery dates
SELECT COUNT(*) AS MissingDeliveryDates
FROM silver.Sales
WHERE DeliveryDate IS NULL;

-- Validate currency codes
SELECT
    CurrencyCode,
    COUNT(*) AS TotalRecords
FROM silver.Sales
GROUP BY CurrencyCode
ORDER BY TotalRecords DESC;

--Check hidden characters
SELECT *
FROM silver.Sales
WHERE CHARINDEX(CHAR(13), CurrencyCode) > 0
   OR CHARINDEX(CHAR(10), CurrencyCode) > 0
   OR CHARINDEX(CHAR(9), CurrencyCode) > 0;

   -- Validate delivery dates
   SELECT *
FROM silver.Sales
WHERE DeliveryDate < OrderDate;

---Validate date range
SELECT
    MIN(OrderDate) AS FirstOrderDate,
    MAX(OrderDate) AS LastOrderDate
FROM silver.Sales;


--- Data profiling and quality checks  for stores ---
-- Understand raw data
SELECT TOP 10 *
FROM bronze.Stores;

-- Check total records
SELECT COUNT(*) AS TotalStores
FROM bronze.Stores;

--Check duplicate store keys
SELECT
    StoreKey,
    COUNT(*) AS DuplicateCount
FROM bronze.Stores
GROUP BY StoreKey
HAVING COUNT(*) > 1;

--Check NULL and empty values
SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN StoreKey IS NULL
        THEN 1 ELSE 0 END) AS MissingStoreKey,

    SUM(CASE WHEN NULLIF(TRIM(Country), '') IS NULL
        THEN 1 ELSE 0 END) AS MissingCountry,

    SUM(CASE WHEN NULLIF(TRIM(State), '') IS NULL
        THEN 1 ELSE 0 END) AS MissingState,

    SUM(CASE WHEN NULLIF(TRIM(
        CAST([Square Meters] AS VARCHAR(100))), '') IS NULL
        THEN 1 ELSE 0 END) AS MissingSquareMeters,

    SUM(CASE WHEN NULLIF(TRIM(
        CAST([Open Date] AS VARCHAR(100))), '') IS NULL
        THEN 1 ELSE 0 END) AS MissingOpenDate

FROM bronze.Stores;

--Check unwanted spaces
SELECT *
FROM bronze.Stores
WHERE DATALENGTH(Country)
      <> DATALENGTH(TRIM(Country))
   OR DATALENGTH(State)
      <> DATALENGTH(TRIM(State));

-- Check hidden characters
SELECT
    StoreKey,
    [Open Date],
    UNICODE(RIGHT([Open Date], 1))
        AS LastCharacterCode
FROM bronze.Stores
WHERE CHARINDEX(CHAR(13), [Open Date]) > 0
   OR CHARINDEX(CHAR(10), [Open Date]) > 0
   OR CHARINDEX(CHAR(9), [Open Date]) > 0;

-- Understand opening date format
SELECT TOP 20
    StoreKey,
    [Open Date]
FROM bronze.Stores;

-- Check date conversion issues
SELECT
    StoreKey,
    [Open Date]
FROM bronze.Stores
WHERE TRY_CONVERT(
    DATE,
    NULLIF(TRIM([Open Date]), ''),
    101
) IS NULL;

--Check Square Meters conversion
SELECT
    StoreKey,
    [Square Meters]
FROM bronze.Stores
WHERE NULLIF(TRIM(
    CAST([Square Meters] AS VARCHAR(100))), '') IS NOT NULL

AND TRY_CONVERT(
    DECIMAL(18,2),
    [Square Meters]
) IS NULL;

--Check Square Meters business rules
SELECT *
FROM bronze.Stores
WHERE TRY_CONVERT(
    DECIMAL(18,2),
    [Square Meters]
) <= 0;

--Also check the store size distribution.
SELECT
    MIN(TRY_CONVERT(DECIMAL(18,2), [Square Meters]))
        AS MinimumStoreSize,

    MAX(TRY_CONVERT(DECIMAL(18,2), [Square Meters]))
        AS MaximumStoreSize,

    AVG(TRY_CONVERT(DECIMAL(18,2), [Square Meters]))
        AS AverageStoreSize,

    SUM(TRY_CONVERT(DECIMAL(18,2), [Square Meters]))
        AS TotalStoreArea

FROM bronze.Stores;

--Check country-wise store distribution
SELECT
    Country,
    COUNT(*) AS TotalStores
FROM bronze.Stores
GROUP BY Country
ORDER BY TotalStores DESC;

--Check state-wise store distribution
SELECT
    Country,
    State,
    COUNT(*) AS TotalStores
FROM bronze.Stores
GROUP BY Country, State
ORDER BY Country, TotalStores DESC;

--Investigate the online store
SELECT *
FROM bronze.Stores
WHERE StoreKey = 0
   OR Country LIKE '%Online%'
   OR State LIKE '%Online%';

   --We need to understand how the dataset represents online and physical stores.
   SELECT
    st.StoreKey,
    st.Country,
    st.State,
    COUNT(s.OrderNumber) AS TotalSalesRecords,

    SUM(CASE WHEN s.OrderNumber IS NOT NULL
              AND s.DeliveryDate IS NULL
        THEN 1 ELSE 0 END) AS MissingDeliveryDates,

    SUM(CASE WHEN s.DeliveryDate IS NOT NULL
        THEN 1 ELSE 0 END) AS AvailableDeliveryDates

FROM bronze.Stores st
LEFT JOIN silver.Sales s
    ON st.StoreKey = s.StoreKey

GROUP BY
    st.StoreKey,
    st.Country,
    st.State

ORDER BY st.StoreKey;

--Check store opening date range
SELECT
    MIN(TRY_CONVERT(DATE, [Open Date], 101))
        AS FirstStoreOpenDate,

    MAX(TRY_CONVERT(DATE, [Open Date], 101))
        AS LastStoreOpenDate

FROM bronze.Stores;

--Check sales before store opening date
SELECT
    s.OrderNumber,
    s.StoreKey,
    s.OrderDate,
    st.[Open Date]
FROM silver.Sales s
INNER JOIN bronze.Stores st
    ON s.StoreKey = st.StoreKey
WHERE s.OrderDate <
      TRY_CONVERT(DATE, st.[Open Date], 101);

-- Recheck store counts
SELECT
    COUNT(*) AS TotalStores,
    COUNT(DISTINCT StoreKey) AS UniqueStores,
    COUNT(DISTINCT Country) AS TotalCountries,
    SUM(CASE WHEN StoreKey = 0
        THEN 1 ELSE 0 END) AS OnlineStores,
    SUM(CASE WHEN StoreKey <> 0
        THEN 1 ELSE 0 END) AS PhysicalStores
FROM bronze.Stores;

-- Recheck country distribution
SELECT
    Country,
    COUNT(*) AS TotalStores
FROM bronze.Stores
GROUP BY Country
ORDER BY TotalStores DESC;
 -- Recheck store area
 WITH StoreArea AS
(
    SELECT
        StoreKey,
        TRY_CONVERT(
            DECIMAL(18,2),
            NULLIF(
                TRIM(CAST([Square Meters] AS VARCHAR(100))),
                ''
            )
        ) AS SquareMeters
    FROM bronze.Stores
)
SELECT
    COUNT(*) AS TotalPhysicalStores,
    COUNT(SquareMeters) AS StoresWithArea,
    MIN(SquareMeters) AS MinimumArea,
    MAX(SquareMeters) AS MaximumArea,
    AVG(SquareMeters) AS AverageArea,
    SUM(SquareMeters) AS TotalArea
FROM StoreArea
WHERE StoreKey <> 0;

--Identify the exact hidden characters
SELECT
    StoreKey,
    [Open Date],
    LEN([Open Date]) AS CharacterLength,
    DATALENGTH([Open Date]) AS ByteLength,
    UNICODE(RIGHT([Open Date], 1)) AS LastCharacterCode,
    CONVERT(
        VARCHAR(MAX),
        CONVERT(VARBINARY(MAX), [Open Date]),
        2
    ) AS HexValue
FROM bronze.Stores
ORDER BY StoreKey;

--Clean and convert opening dates
SELECT
    StoreKey,
    [Open Date] AS OriginalOpenDate,

    TRY_CONVERT(
        DATE,
        NULLIF(
            TRIM(
                REPLACE(
                    REPLACE(
                        REPLACE(
                            REPLACE(
                                REPLACE(
                                    [Open Date],
                                    CHAR(13), ''),
                                CHAR(10), ''),
                            CHAR(9), ''),
                        CHAR(30), ''),
                    NCHAR(160), '')
            ),
            ''
        ),
        101
    ) AS CleanedOpenDate

FROM bronze.Stores;

--Check remaining conversion issues
WITH CleanedStores AS
(
    SELECT
        StoreKey,
        [Open Date],

        TRY_CONVERT(
            DATE,
            NULLIF(
                TRIM(
                    REPLACE(
                        REPLACE(
                            REPLACE(
                                REPLACE(
                                    REPLACE(
                                        [Open Date],
                                        CHAR(13), ''),
                                    CHAR(10), ''),
                                CHAR(9), ''),
                            CHAR(30), ''),
                        NCHAR(160), '')
                ),
                ''
            ),
            101
        ) AS CleanedOpenDate

    FROM bronze.Stores
)
SELECT *
FROM CleanedStores
WHERE CleanedOpenDate IS NULL;

--- Final Silver Stores validation ----
SELECT
    'Bronze' AS Layer,
    COUNT(*) AS TotalStores
FROM bronze.Stores

UNION ALL

SELECT
    'Silver',
    COUNT(*)
FROM silver.Stores;

---Check cleaned data
SELECT *
FROM silver.Stores
ORDER BY StoreKey;

--Validate StoreType
SELECT
    StoreType,
    COUNT(*) AS TotalStores
FROM silver.Stores
GROUP BY StoreType;

---Validate store area
SELECT
    COUNT(*) AS TotalPhysicalStores,
    MIN(SquareMeters) AS MinimumArea,
    MAX(SquareMeters) AS MaximumArea,
    AVG(SquareMeters) AS AverageArea,
    SUM(SquareMeters) AS TotalArea
FROM silver.Stores
WHERE StoreType = 'Physical';

---Validate missing store area
SELECT *
FROM silver.Stores
WHERE SquareMeters IS NULL;

--Validate opening date range
SELECT
    MIN(OpenDate) AS FirstStoreOpenDate,
    MAX(OpenDate) AS LastStoreOpenDate
FROM silver.Stores;

-- Validate referential integrity
SELECT s.*
FROM silver.Sales s
LEFT JOIN silver.Stores st
    ON s.StoreKey = st.StoreKey
WHERE st.StoreKey IS NULL;

---Online vs physical sales analysis
SELECT
    st.StoreType,
    COUNT(*) AS TotalSalesRecords,
    COUNT(DISTINCT s.OrderNumber) AS TotalOrders,
    SUM(s.Quantity) AS TotalUnitsSold,

    SUM(CASE
        WHEN s.DeliveryDate IS NULL
        THEN 1 ELSE 0
    END) AS MissingDeliveryDates

FROM silver.Sales s
INNER JOIN silver.Stores st
    ON s.StoreKey = st.StoreKey

GROUP BY st.StoreType;

--- Data profiling and quality checks for Exchange rate table ---
SELECT TOP 10 *
FROM bronze.Exchange_Rates;

--Check total records
SELECT COUNT(*) AS TotalRecords
FROM bronze.Exchange_Rates;

--Check duplicate records
SELECT
    [Date],
    Currency,
    COUNT(*) AS DuplicateCount
FROM bronze.Exchange_Rates
GROUP BY [Date], Currency
HAVING COUNT(*) > 1;

--Check NULL and empty values
SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN NULLIF(
        TRIM(CAST([Date] AS VARCHAR(100))), ''
        ) IS NULL THEN 1 ELSE 0 END)
        AS MissingDate,

    SUM(CASE WHEN NULLIF(
        TRIM(Currency), ''
        ) IS NULL THEN 1 ELSE 0 END)
        AS MissingCurrency,

    SUM(CASE WHEN NULLIF(
        TRIM(CAST([Exchange] AS VARCHAR(100))), ''
        ) IS NULL THEN 1 ELSE 0 END)
        AS MissingExchangeRate

FROM bronze.Exchange_Rates;

--Check unwanted spaces
SELECT *
FROM bronze.Exchange_Rates
WHERE DATALENGTH(Currency)
      <> DATALENGTH(TRIM(Currency));

-- Check hidden characters
SELECT
    [Date],
    Currency,
    [Exchange],
    UNICODE(
        RIGHT(CAST([Exchange] AS VARCHAR(100)), 1)
    ) AS LastCharacterCode
FROM bronze.Exchange_Rates
WHERE CHARINDEX(CHAR(13), 
          CAST([Exchange] AS VARCHAR(100))) > 0
   OR CHARINDEX(CHAR(10), 
          CAST([Exchange] AS VARCHAR(100))) > 0
   OR CHARINDEX(CHAR(9), 
          CAST([Exchange] AS VARCHAR(100))) > 0;

--- Understand date format
SELECT TOP 20
    [Date],
    Currency
FROM bronze.Exchange_Rates;

--Check date conversion issues
SELECT *
FROM bronze.Exchange_Rates
WHERE TRY_CONVERT(
    DATE,
    NULLIF(TRIM([Date]), ''),
    101
) IS NULL;

-- Validate exchange rate business rules
SELECT *
FROM bronze.Exchange_Rates
WHERE TRY_CONVERT(
    DECIMAL(18,8),
    [Exchange]
) <= 0;

---Check currency distribution
SELECT
    Currency,
    COUNT(*) AS TotalRecords
FROM bronze.Exchange_Rates
GROUP BY Currency
ORDER BY TotalRecords DESC;

--Check exchange rate distribution
SELECT
    Currency,

    MIN(TRY_CONVERT(DECIMAL(18,8), [Exchange]))
        AS MinimumRate,

    MAX(TRY_CONVERT(DECIMAL(18,8), [Exchange]))
        AS MaximumRate,

    AVG(TRY_CONVERT(DECIMAL(18,8), [Exchange]))
        AS AverageRate

FROM bronze.Exchange_Rates
GROUP BY Currency;

----Validate USD exchange rates
SELECT *
FROM bronze.Exchange_Rates
WHERE TRIM(Currency) = 'USD'
  AND TRY_CONVERT(DECIMAL(18,8), [Exchange]) <> 1;

  --Check exchange rate date range
  SELECT
    MIN(TRY_CONVERT(DATE, [Date], 101))
        AS FirstExchangeDate,

    MAX(TRY_CONVERT(DATE, [Date], 101))
        AS LastExchangeDate,

    COUNT(DISTINCT TRY_CONVERT(DATE, [Date], 101))
        AS TotalUniqueDates

FROM bronze.Exchange_Rates;

--- Recheck record counts
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT Currency) AS UniqueCurrencies,
    COUNT(DISTINCT [Date]) AS UniqueDates
FROM bronze.Exchange_Rates;

--- Recheck currency distribution
SELECT
    Currency,
    COUNT(*) AS TotalRecords
FROM bronze.Exchange_Rates
GROUP BY Currency
ORDER BY TotalRecords DESC;

-- Check unexpected currencies
SELECT *
FROM bronze.Exchange_Rates
WHERE UPPER(TRIM(Currency))
      NOT IN ('USD', 'EUR', 'GBP', 'CAD', 'AUD')
   OR Currency IS NULL;

-- We previously executed:
SELECT *
FROM bronze.Exchange_Rates
WHERE TRY_CONVERT(
    DECIMAL(18,8), [Exchange]
) <= 0;

---Identify numeric conversion failures
SELECT
    [Date],
    Currency,
    [Exchange],
    TRY_CONVERT(
        DECIMAL(18,8), [Exchange]
    ) AS ConvertedRate
FROM bronze.Exchange_Rates
WHERE TRY_CONVERT(
    DECIMAL(18,8), [Exchange]
) IS NULL;

---Identify hidden characters
SELECT TOP 20
    [Exchange],
    LEN([Exchange]) AS CharacterLength,
    DATALENGTH([Exchange]) AS ByteLength,
    UNICODE(RIGHT([Exchange], 1))
        AS LastCharacterCode,

    CONVERT(
        VARCHAR(MAX),
        CONVERT(VARBINARY(MAX), [Exchange]),
        2
    ) AS HexValue

FROM bronze.Exchange_Rates;

---Clean and convert exchange rates
SELECT TOP 20
    [Date],
    Currency,
    [Exchange] AS OriginalExchangeRate,

    TRY_CONVERT(
        DECIMAL(18,8),
        NULLIF(
            TRIM(
                REPLACE(
                    REPLACE(
                        REPLACE(
                            REPLACE(
                                REPLACE(
                                    [Exchange],
                                    CHAR(13), ''),
                                CHAR(10), ''),
                            CHAR(9), ''),
                        CHAR(30), ''),
                    NCHAR(160), '')
            ),
            ''
        )
    ) AS CleanedExchangeRate

FROM bronze.Exchange_Rates;

---Check remaining conversion issues
WITH CleanedExchangeRates AS
(
    SELECT
        [Date],
        Currency,
        [Exchange],

        TRY_CONVERT(
            DECIMAL(18,8),
            NULLIF(
                TRIM(
                    REPLACE(
                        REPLACE(
                            REPLACE(
                                REPLACE(
                                    REPLACE(
                                        [Exchange],
                                        CHAR(13), ''),
                                    CHAR(10), ''),
                                CHAR(9), ''),
                            CHAR(30), ''),
                        NCHAR(160), '')
                ),
                ''
            )
        ) AS CleanedRate

    FROM bronze.Exchange_Rates
)
SELECT *
FROM CleanedExchangeRates
WHERE CleanedRate IS NULL
   OR CleanedRate <= 0;


   --Check daily currency availability
   SELECT
    TRY_CONVERT(DATE, [Date], 101) AS ExchangeDate,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT UPPER(TRIM(Currency)))
        AS UniqueCurrencies
FROM bronze.Exchange_Rates
GROUP BY TRY_CONVERT(DATE, [Date], 101)
HAVING COUNT(*) <> 5
    OR COUNT(DISTINCT UPPER(TRIM(Currency))) <> 5;

    --Check missing exchange rates for Sales
    SELECT
    s.CurrencyCode,
    COUNT(*) AS MissingExchangeRates
FROM silver.Sales s
WHERE NOT EXISTS
(
    SELECT 1
    FROM bronze.Exchange_Rates e
    WHERE TRY_CONVERT(DATE, e.[Date], 101)
          = s.OrderDate
      AND UPPER(TRIM(e.Currency))
          = s.CurrencyCode
)
GROUP BY s.CurrencyCode;

---- Final Silver Exchange Rates validation
SELECT
    'Bronze' AS Layer,
    COUNT(*) AS TotalRecords
FROM bronze.Exchange_Rates

UNION ALL

SELECT
    'Silver',
    COUNT(*)
FROM silver.Exchange_Rates;

----- Complete Silver layer validation
SELECT 'Customers' AS TableName,
       COUNT(*) AS TotalRecords
FROM silver.Customers

UNION ALL

SELECT 'Products', COUNT(*)
FROM silver.Products

UNION ALL

SELECT 'Sales', COUNT(*)
FROM silver.Sales

UNION ALL

SELECT 'Stores', COUNT(*)
FROM silver.Stores

UNION ALL

SELECT 'Exchange Rates', COUNT(*)
FROM silver.Exchange_Rates;

