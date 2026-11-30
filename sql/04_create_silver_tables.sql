USE GlobalElectronicsDB;
GO

-- 1. Duplicate Customers
SELECT
    CustomerKey,
    COUNT(*) AS DuplicateCount
FROM bronze.Customers
GROUP BY CustomerKey
HAVING COUNT(*) > 1;


-- 2. Duplicate Products
SELECT
    ProductKey,
    COUNT(*) AS DuplicateCount
FROM bronze.Products
GROUP BY ProductKey
HAVING COUNT(*) > 1;


--Duplicate Stores 
SELECT
    StoreKey,
    COUNT(*) AS DuplicateCount
FROM bronze.Stores
GROUP BY StoreKey
HAVING COUNT(*)>1;

--DUPLICATE SALES LINE ITEMS 
SELECT 
    [Order Number],
    [Line Item],
    COUNT(*) AS DuplicateCount
FROM bronze.Sales
GROUP BY 
    [Order Number],
    [Line Item]
HAVING COUNT(*)>1;


-- 5. Duplicate Exchange Rates
SELECT
    [Date],
    Currency,
    COUNT(*) AS DuplicateCount
FROM bronze.Exchange_Rates
GROUP BY
    [Date],
    Currency
HAVING COUNT(*) > 1;



SELECT
    'Sales Order Date' AS CheckName,
    COUNT(*) AS TotalRows,
    SUM(CASE WHEN TRY_CONVERT(DATE, [Order Date], 101) IS NULL
        THEN 1 ELSE 0 END) AS InvalidValues
FROM bronze.Sales

UNION ALL

SELECT
    'Product Unit Cost',
    COUNT(*),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,2),
        REPLACE(REPLACE([Unit Cost USD], '$', ''), ',', '')) IS NULL
        THEN 1 ELSE 0 END)
FROM bronze.Products

UNION ALL

SELECT
    'Product Unit Price',
    COUNT(*),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,2),
        REPLACE(REPLACE([Unit Price USD], '$', ''), ',', '')) IS NULL
        THEN 1 ELSE 0 END)
FROM bronze.Products

UNION ALL

SELECT
    'Exchange Rate',
    COUNT(*),
    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,6), Exchange) IS NULL
        THEN 1 ELSE 0 END)
FROM bronze.Exchange_Rates;





USE GlobalElectronicsDB;
GO

SELECT
    'Missing Customers' AS CheckName,
    COUNT(*) AS InvalidRecords
FROM bronze.Sales s
LEFT JOIN bronze.Customers c
    ON s.CustomerKey = c.CustomerKey
WHERE c.CustomerKey IS NULL

UNION ALL

SELECT
    'Missing Products',
    COUNT(*)
FROM bronze.Sales s
LEFT JOIN bronze.Products p
    ON s.ProductKey = p.ProductKey
WHERE p.ProductKey IS NULL

UNION ALL

SELECT
    'Missing Stores',
    COUNT(*)
FROM bronze.Sales s
LEFT JOIN bronze.Stores st
    ON s.StoreKey = st.StoreKey
WHERE st.StoreKey IS NULL;