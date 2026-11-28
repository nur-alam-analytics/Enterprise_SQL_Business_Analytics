/*
Create practical indexes after initial data load and data-quality checks.
Do not create duplicate indexes if you have already added equivalent indexes.
*/
USE MavenMarketAnalytics;
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Transactions1997_Date_Customer'
      AND object_id = OBJECT_ID('stg.Transactions1997')
)
    CREATE NONCLUSTERED INDEX IX_Transactions1997_Date_Customer
    ON stg.Transactions1997(transaction_date, customer_id)
    INCLUDE(product_id, store_id);

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Transactions1998_Date_Customer'
      AND object_id = OBJECT_ID('stg.Transactions1998')
)
    CREATE NONCLUSTERED INDEX IX_Transactions1998_Date_Customer
    ON stg.Transactions1998(transaction_date, customer_id)
    INCLUDE(product_id, store_id);

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Returns_Product_Store'
      AND object_id = OBJECT_ID('stg.Returns')
)
    CREATE NONCLUSTERED INDEX IX_Returns_Product_Store
    ON stg.Returns(product_id, store_id)
    INCLUDE(return_date, quantity);

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Customers_CustomerId'
      AND object_id = OBJECT_ID('stg.Customers')
)
    CREATE NONCLUSTERED INDEX IX_Customers_CustomerId
    ON stg.Customers(customer_id);

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Products_ProductId'
      AND object_id = OBJECT_ID('stg.Products')
)
    CREATE NONCLUSTERED INDEX IX_Products_ProductId
    ON stg.Products(product_id);

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Stores_StoreId'
      AND object_id = OBJECT_ID('stg.Stores')
)
    CREATE NONCLUSTERED INDEX IX_Stores_StoreId
    ON stg.Stores(store_id);
GO

/* Performance exercise:
   In SSMS enable Include Actual Execution Plan (Ctrl+M).
   Compare a date-filtered query before and after index creation.
   Record elapsed time, logical reads and plan differences in your README.
*/
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    customer_id,
    COUNT_BIG(*) AS purchase_lines
FROM stg.Transactions1998
WHERE transaction_date >= '1998-01-01'
  AND transaction_date < '1998-07-01'
GROUP BY customer_id
ORDER BY purchase_lines DESC;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
