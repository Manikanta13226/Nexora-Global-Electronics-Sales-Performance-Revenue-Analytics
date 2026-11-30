-- Create the Silver Customers table
CREATE TABLE silver.Customers
(
    CustomerKey INT NOT NULL PRIMARY KEY,
    Gender NVARCHAR(30),
    Name NVARCHAR(300),
    City NVARCHAR(300),
    StateCode NVARCHAR(100),
    State NVARCHAR(300),
    ZipCode NVARCHAR(100),
    Country NVARCHAR(200),
    Continent NVARCHAR(200),
    Birthday DATE
);


-- Insert data from Bronze to Silver
INSERT INTO silver.Customers
(
    CustomerKey,
    Gender,
    Name,
    City,
    StateCode,
    State,
    ZipCode,
    Country,
    Continent,
    Birthday
)
SELECT
    CAST(CustomerKey AS INT),
    TRIM(Gender),
    TRIM(Name),
    TRIM(City),
    TRIM([State Code]),
    TRIM(State),
    TRIM([Zip Code]),
    TRIM(Country),
    TRIM(Continent),
    CONVERT(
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
    )
FROM bronze.Customers;

-- Validate Bronze and Silver record counts
SELECT 'Bronze' AS Layer, COUNT(*) AS TotalCustomers
FROM bronze.Customers

UNION ALL

SELECT 'Silver', COUNT(*)
FROM silver.Customers;


-- Create Silver Products table
CREATE TABLE silver.Products
(
    ProductKey INT NOT NULL PRIMARY KEY,
    ProductName NVARCHAR(500),
    Brand NVARCHAR(100),
    Color NVARCHAR(100),
    UnitCostUSD DECIMAL(18,2),
    UnitPriceUSD DECIMAL(18,2),
    SubcategoryKey INT,
    Subcategory NVARCHAR(300),
    CategoryKey INT,
    Category NVARCHAR(300)
);


-- Insert cleaned data into Silver
INSERT INTO silver.Products
(
    ProductKey,
    ProductName,
    Brand,
    Color,
    UnitCostUSD,
    UnitPriceUSD,
    SubcategoryKey,
    Subcategory,
    CategoryKey,
    Category
)
SELECT
    CAST(ProductKey AS INT),
    TRIM([Product Name]),
    TRIM(Brand),
    TRIM(Color),

    CAST(
        TRIM(REPLACE(REPLACE(
            [Unit Cost USD], '$', ''), ',', ''))
        AS DECIMAL(18,2)
    ),

    CAST(
        TRIM(REPLACE(REPLACE(
            [Unit Price USD], '$', ''), ',', ''))
        AS DECIMAL(18,2)
    ),

    CAST(SubcategoryKey AS INT),
    TRIM(Subcategory),
    CAST(CategoryKey AS INT),

    TRIM(
        REPLACE(
            REPLACE(
                REPLACE(Category, CHAR(13), ''),
                CHAR(10), ''),
            CHAR(9), '')
    )

FROM bronze.Products;

-- Final Silver layer validation
SELECT 'Bronze' AS Layer, COUNT(*) AS TotalProducts
FROM bronze.Products

UNION ALL

SELECT 'Silver', COUNT(*)
FROM silver.Products;

--- Create Silver Sales table ---
CREATE TABLE silver.Sales
(
    OrderNumber INT NOT NULL,
    LineItem INT NOT NULL,
    OrderDate DATE NOT NULL,
    DeliveryDate DATE NULL,
    CustomerKey INT NOT NULL,
    StoreKey INT NOT NULL,
    ProductKey INT NOT NULL,
    Quantity INT NOT NULL,
    CurrencyCode VARCHAR(10) NOT NULL,

    CONSTRAINT PK_Silver_Sales
        PRIMARY KEY (OrderNumber, LineItem)
);

--- Insert cleaned data into Silver --- 
INSERT INTO silver.Sales
(
    OrderNumber,
    LineItem,
    OrderDate,
    DeliveryDate,
    CustomerKey,
    StoreKey,
    ProductKey,
    Quantity,
    CurrencyCode
)
SELECT
    CAST([Order Number] AS INT),

    CAST([Line Item] AS INT),

    CONVERT(
        DATE,
        TRIM([Order Date]),
        101
    ),

    CONVERT(
        DATE,
        NULLIF(TRIM([Delivery Date]), ''),
        101
    ),

    CAST(CustomerKey AS INT),

    CAST(StoreKey AS INT),

    CAST(ProductKey AS INT),

    CAST(Quantity AS INT),

    UPPER(
        TRIM(
            REPLACE(
                REPLACE(
                    REPLACE([Currency Code], CHAR(13), ''),
                    CHAR(10), ''),
                CHAR(9), '')
        )
    )

FROM bronze.Sales;


--- Create Silver Stores table ----
CREATE TABLE silver.Stores
(
    StoreKey INT NOT NULL PRIMARY KEY,
    Country NVARCHAR(100),
    State NVARCHAR(200),
    SquareMeters DECIMAL(18,2),
    OpenDate DATE NOT NULL,
    StoreType VARCHAR(20) NOT NULL
);

--Create a derived StoreType column
SELECT
    StoreKey,
    Country,
    State,
    CASE
        WHEN StoreKey = 0 THEN 'Online'
        ELSE 'Physical'
    END AS StoreType
FROM bronze.Stores;

--  Insert cleaned data into Silver Stores
INSERT INTO silver.Stores
(
    StoreKey,
    Country,
    State,
    SquareMeters,
    OpenDate,
    StoreType
)
SELECT
    CAST(StoreKey AS INT),

    TRIM(Country),

    TRIM(State),

    CAST(
        NULLIF(
            TRIM(CAST([Square Meters] AS VARCHAR(100))),
            ''
        )
        AS DECIMAL(18,2)
    ),

    CONVERT(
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
    ),

    CASE
        WHEN StoreKey = 0 THEN 'Online'
        ELSE 'Physical'
    END

FROM bronze.Stores;


----- Create Silver Exchange Rates table -----
CREATE TABLE silver.Exchange_Rates
(
    ExchangeDate DATE NOT NULL,
    CurrencyCode VARCHAR(10) NOT NULL,
    ExchangeRate DECIMAL(18,8) NOT NULL,

    CONSTRAINT PK_Silver_ExchangeRates
        PRIMARY KEY (ExchangeDate, CurrencyCode),

    CONSTRAINT CHK_ExchangeRate_Positive
        CHECK (ExchangeRate > 0)
);

--- Insert cleaned data into Silver----
INSERT INTO silver.Exchange_Rates
(
    ExchangeDate,
    CurrencyCode,
    ExchangeRate
)
SELECT
    CONVERT(
        DATE,
        NULLIF(TRIM([Date]), ''),
        101
    ),

    UPPER(TRIM(Currency)),

    CONVERT(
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
    )

FROM bronze.Exchange_Rates;

