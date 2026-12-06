/*
Create raw staging tables. Data is intentionally permissive:
- source identifiers are retained
- no foreign keys are applied at the staging layer
- source rows can be audited before transformation
Import CSVs into these tables using SSMS Import Data.

IMPORTANT: This is a destructive reset script. It drops and recreates all
staging tables. The guard below stops accidental re-execution when any
staging table already exists. Only remove the guard and intentionally reset
the staging layer after backing up or reloading the source CSVs.
*/
USE MavenMarketAnalytics;
GO

IF EXISTS
(
    SELECT 1
    FROM sys.tables t
    INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE s.name = N'stg'
      AND t.name IN
      (
          N'Transactions1997', N'Transactions1998', N'Returns',
          N'Calendar', N'Stores', N'Regions', N'Products', N'Customers'
      )
)
BEGIN
    THROW 51000,
        'Staging tables already exist. This script resets the staging layer; back up or intentionally remove existing tables before running it again.',
        1;
END;
GO

DROP TABLE IF EXISTS stg.Transactions1997;
DROP TABLE IF EXISTS stg.Transactions1998;
DROP TABLE IF EXISTS stg.Returns;
DROP TABLE IF EXISTS stg.Calendar;
DROP TABLE IF EXISTS stg.Stores;
DROP TABLE IF EXISTS stg.Regions;
DROP TABLE IF EXISTS stg.Products;
DROP TABLE IF EXISTS stg.Customers;
GO

CREATE TABLE stg.Customers
(
    customer_id              INT NULL,
    customer_acct_num        NVARCHAR(50) NULL,
    first_name               NVARCHAR(100) NULL,
    last_name                NVARCHAR(100) NULL,
    customer_address         NVARCHAR(255) NULL,
    customer_city            NVARCHAR(100) NULL,
    customer_state_province  NVARCHAR(100) NULL,
    customer_country         NVARCHAR(100) NULL,
    customer_postal_code     NVARCHAR(30) NULL,
    birthdate                DATE NULL,
    marital_status           NVARCHAR(20) NULL,
    yearly_income            NVARCHAR(50) NULL,
    gender                   NVARCHAR(20) NULL,
    total_children           INT NULL,
    num_children_at_home     INT NULL,
    education                NVARCHAR(100) NULL,
    acct_open_date           DATE NULL,
    member_card              NVARCHAR(50) NULL,
    occupation               NVARCHAR(100) NULL,
    homeowner                NVARCHAR(20) NULL
);
GO

CREATE TABLE stg.Products
(
    product_id             INT NULL,
    product_brand          NVARCHAR(100) NULL,
    product_name           NVARCHAR(255) NULL,
    product_sku            NVARCHAR(100) NULL,
    product_retail_price   DECIMAL(12,2) NULL,
    product_cost           DECIMAL(12,2) NULL,
    product_weight         DECIMAL(12,3) NULL,
    recyclable             INT NULL,
    low_fat                INT NULL,
    discount_price         DECIMAL(12,2) NULL
);
GO

CREATE TABLE stg.Regions
(
    region_id       INT NULL,
    sales_district  NVARCHAR(100) NULL,
    sales_region    NVARCHAR(100) NULL
);
GO

CREATE TABLE stg.Stores
(
    store_id              INT NULL,
    region_id             INT NULL,
    store_type            NVARCHAR(100) NULL,
    store_name            NVARCHAR(255) NULL,
    store_street_address  NVARCHAR(255) NULL,
    store_city            NVARCHAR(100) NULL,
    store_state           NVARCHAR(100) NULL,
    store_country         NVARCHAR(100) NULL,
    store_phone           NVARCHAR(50) NULL,
    first_opened_date     DATE NULL,
    last_remodel_date     DATE NULL,
    total_sqft            INT NULL,
    grocery_sqft          INT NULL
);
GO

CREATE TABLE stg.Calendar
(
    [date]          DATE NULL,
    [Start of Week] DATE NULL,
    [Name of Day]   NVARCHAR(30) NULL,
    [Start of Month] DATE NULL,
    [Name of Month] NVARCHAR(30) NULL,
    [Quarter]       INT NULL,
    [Year]          INT NULL
);
GO

CREATE TABLE stg.Transactions1997
(
    transaction_date DATE NULL,
    stock_date       DATE NULL,
    product_id       INT NULL,
    customer_id      INT NULL,
    store_id         INT NULL
);
GO

CREATE TABLE stg.Transactions1998
(
    transaction_date DATE NULL,
    stock_date       DATE NULL,
    product_id       INT NULL,
    customer_id      INT NULL,
    store_id         INT NULL
);
GO

CREATE TABLE stg.Returns
(
    return_date DATE NULL,
    product_id  INT NULL,
    store_id    INT NULL,
    quantity    INT NULL
);
GO

/* After import, confirm counts. These should be non-zero. */
SELECT 'Customers' AS table_name, COUNT_BIG(*) AS row_count FROM stg.Customers
UNION ALL SELECT 'Products', COUNT_BIG(*) FROM stg.Products
UNION ALL SELECT 'Regions', COUNT_BIG(*) FROM stg.Regions
UNION ALL SELECT 'Stores', COUNT_BIG(*) FROM stg.Stores
UNION ALL SELECT 'Calendar', COUNT_BIG(*) FROM stg.Calendar
UNION ALL SELECT 'Transactions1997', COUNT_BIG(*) FROM stg.Transactions1997
UNION ALL SELECT 'Transactions1998', COUNT_BIG(*) FROM stg.Transactions1998
UNION ALL SELECT 'Returns', COUNT_BIG(*) FROM stg.Returns;
GO
