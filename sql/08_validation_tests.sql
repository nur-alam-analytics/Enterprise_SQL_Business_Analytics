/*
Project validation tests.
These checks do not invent expected totals. They test structural and logical
conditions against the data actually imported by the analyst.
*/
USE MavenMarketAnalytics;
GO

-- Test 1: all staging tables contain rows
SELECT table_name, row_count,
       CASE WHEN row_count > 0 THEN 'PASS' ELSE 'FAIL' END AS test_status
FROM
(
    SELECT 'Customers' AS table_name, COUNT_BIG(*) AS row_count FROM stg.Customers
    UNION ALL SELECT 'Products', COUNT_BIG(*) FROM stg.Products
    UNION ALL SELECT 'Stores', COUNT_BIG(*) FROM stg.Stores
    UNION ALL SELECT 'Regions', COUNT_BIG(*) FROM stg.Regions
    UNION ALL SELECT 'Transactions1997', COUNT_BIG(*) FROM stg.Transactions1997
    UNION ALL SELECT 'Transactions1998', COUNT_BIG(*) FROM stg.Transactions1998
) q;

-- Test 2: dimension key uniqueness
SELECT 'Customers.customer_id' AS tested_key, COUNT(*) AS duplicate_key_groups
FROM (SELECT customer_id FROM stg.Customers GROUP BY customer_id HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'Products.product_id', COUNT(*)
FROM (SELECT product_id FROM stg.Products GROUP BY product_id HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'Stores.store_id', COUNT(*)
FROM (SELECT store_id FROM stg.Stores GROUP BY store_id HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'Regions.region_id', COUNT(*)
FROM (SELECT region_id FROM stg.Regions GROUP BY region_id HAVING COUNT(*) > 1) d;

-- Test 3: no negative product prices or costs
SELECT
    SUM(CASE WHEN product_retail_price < 0 THEN 1 ELSE 0 END) AS negative_retail_prices,
    SUM(CASE WHEN product_cost < 0 THEN 1 ELSE 0 END) AS negative_product_costs
FROM stg.Products;

-- Test 4: view row count must equal combined source transaction row count
SELECT
    (SELECT COUNT_BIG(*) FROM stg.Transactions1997)
      + (SELECT COUNT_BIG(*) FROM stg.Transactions1998) AS source_rows,
    (SELECT COUNT_BIG(*) FROM analytics.vw_SalesLines) AS view_rows,
    CASE WHEN
      (SELECT COUNT_BIG(*) FROM stg.Transactions1997)
      + (SELECT COUNT_BIG(*) FROM stg.Transactions1998)
      = (SELECT COUNT_BIG(*) FROM analytics.vw_SalesLines)
      THEN 'PASS' ELSE 'FAIL' END AS test_status;

-- Test 5: gross profit arithmetic reconciliation
SELECT TOP (20)
    product_id,
    product_name,
    product_retail_price,
    product_cost,
    unit_gross_profit,
    CAST(product_retail_price - product_cost AS DECIMAL(14,2)) AS expected_unit_gross_profit
FROM analytics.vw_SalesLines
WHERE unit_gross_profit <>
      CAST(product_retail_price - product_cost AS DECIMAL(14,2));

-- Test 6: transaction date coverage
SELECT
    MIN(transaction_date) AS first_transaction_date,
    MAX(transaction_date) AS last_transaction_date,
    COUNT_BIG(*) AS total_sales_rows
FROM analytics.vw_SalesLines;
GO
