USE master;
GO

IF DB_ID('GlobalElectronicsDB') IS NULL
BEGIN
    CREATE DATABASE GlobalElectronicsDB;
END;
GO


USE GlobalElectronicsDB;
GO

CREATE SCHEMA bronze;
GO

CREATE SCHEMA sliver;
GO

CREATE SCHEMA gold;
GO


