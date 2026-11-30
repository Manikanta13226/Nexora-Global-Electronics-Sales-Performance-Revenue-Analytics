USE GlobalElectronicsDB;
GO

-- Sales
BULK INSERT bronze.Sales
FROM 'C:\Sales Performance and Revenue Analytics\Raw Data\Sales.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Customers
BULK INSERT bronze.Customers
FROM 'C:\Sales Performance and Revenue Analytics\Raw Data\Customers.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '1252',
    TABLOCK
);

-- Products
BULK INSERT bronze.Products
FROM 'C:\Sales Performance and Revenue Analytics\Raw Data\Products.csv'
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
-- Stores
BULK INSERT bronze.Stores
FROM 'C:\Sales Performance and Revenue Analytics\Raw Data\Stores.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Exchange Rates
BULK INSERT bronze.Exchange_Rates
FROM 'C:\Sales Performance and Revenue Analytics\Raw Data\Exchange_Rates.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
);
GO