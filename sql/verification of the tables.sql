USE GlobalElectronicsDB;
GO

SELECT 'Sales' AS TableName, COUNT(*) AS TotalRows
FROM bronze.Sales

UNION ALL

SELECT 'Customers', COUNT(*)
FROM bronze.Customers

UNION ALL

SELECT 'Products', COUNT(*)
FROM bronze.Products

UNION ALL

SELECT 'Stores', COUNT(*)
FROM bronze.Stores

UNION ALL

SELECT 'Exchange_Rates', COUNT(*)
FROM bronze.Exchange_Rates;



SELECT TOP 5 * FROM bronze.Sales;
SELECT TOP 5 * FROM bronze.Customers;
SELECT TOP 5 * FROM bronze.Products;
SELECT TOP 5 * FROM bronze.Stores;
SELECT TOP 5 * FROM bronze.Exchange_Rates;


SELECT
    'Stores' AS TableName,
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT StoreKey) AS UniqueKeys
FROM bronze.Stores;

SELECT
    'Exchange_Rates' AS TableName,
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT Currency) AS UniqueCurrencies
FROM bronze.Exchange_Rates;

SELECT
    COUNT(*) AS TotalExchangeRates,
    COUNT(DISTINCT Currency) AS UniqueCurrencies,
    MIN(TRY_CONVERT(DATE, [Date], 101)) AS FirstDate,
    MAX(TRY_CONVERT(DATE, [Date], 101)) AS LastDate
FROM bronze.Exchange_Rates;