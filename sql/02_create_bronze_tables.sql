Use GlobalElectronicsDB;
go

-- Delete the existing Sales table
DROP TABLE IF EXISTS bronze.Sales;
GO

-- Create the Sales table with correct column order
CREATE TABLE bronze.Sales (
    [Order Number] INT,
    [Line Item] INT,
    [Order Date] VARCHAR(30),
    [Delivery Date] VARCHAR(30),
    CustomerKey INT,
    StoreKey INT,
    ProductKey INT,
    Quantity INT,
    [Currency Code] VARCHAR(10)
);
GO


SELECT
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bronze'
  AND TABLE_NAME = 'Sales'
ORDER BY ORDINAL_POSITION;

BULK INSERT bronze.Sales
FROM 'C:\Sales Performance and Revenue Analytics\Raw Data\Sales.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
);
GO



DROP TABLE IF EXISTS bronze.Customers;
GO

CREATE TABLE bronze.Customers
(
    CustomerKey NVARCHAR(100),
    Gender NVARCHAR(100),
    [Name] NVARCHAR(500),
    City NVARCHAR(300),
    [State Code] NVARCHAR(100),
    [State] NVARCHAR(300),
    [Zip Code] NVARCHAR(100),
    Country NVARCHAR(200),
    Continent NVARCHAR(200),
    Birthday NVARCHAR(100)
);
GO

-- 3. Products
DROP TABLE IF EXISTS bronze.Products;
GO

CREATE TABLE bronze.Products
(
    ProductKey       NVARCHAR(100),
    [Product Name]   NVARCHAR(500),
    Brand            NVARCHAR(200),
    Color            NVARCHAR(100),
    [Unit Cost USD]  NVARCHAR(100),
    [Unit Price USD] NVARCHAR(100),
    SubcategoryKey   NVARCHAR(100),
    Subcategory      NVARCHAR(300),
    CategoryKey      NVARCHAR(100),
    Category         NVARCHAR(300)
);
GO

-- 4. Stores
IF OBJECT_ID('bronze.Stores', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.Stores (
        StoreKey INT,
        Country NVARCHAR(100),
        [State] NVARCHAR(150),
        [Square Meters] VARCHAR(30),
        [Open Date] VARCHAR(30)
    );
END;
GO

-- 5. Exchange Rates
IF OBJECT_ID('bronze.Exchange_Rates', 'U') IS NULL
BEGIN
    CREATE TABLE bronze.Exchange_Rates (
        [Date] VARCHAR(30),
        Currency VARCHAR(10),
        Exchange VARCHAR(50)
    );
END;
GO


