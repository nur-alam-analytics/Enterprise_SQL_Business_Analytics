/*
Project validation tests.
Run after data-quality audit and analytics view creation.
These checks evaluate the imported data; they do not invent expected totals.
Investigate every FAIL or non-zero exception count before using the metrics.
*/
USE MavenMarketAnalytics;
GO

-- Test 1: all eight staging tables contain rows.
WITH TableCounts AS
(
    SELECT 'Customers' AS table_name, COUNT_BIG(*) AS row_count FROM stg.Customers
    UNION ALL SELECT 'Products', COUNT_BIG(*) FROM stg.Products
    UNION ALL SELECT 'Regions', COUNT_BIG(*) FROM stg.Regions
    UNION ALL SELECT 'Stores', COUNT_BIG(*) FROM stg.Stores
    UNION ALL SELECT 'Calendar', COUNT_BIG(*) FROM stg.Calendar
    UNION ALL SELECT 'Transactions1997', COUNT_BIG(*) FROM stg.Transactions1997
    UNION ALL SELECT 'Transactions1998', COUNT_BIG(*) FROM stg.Transactions1998
    UNION ALL SELECT 'Returns', COUNT_BIG(*) FROM stg.Returns
)
SELECT table_name, row_count,
       CASE WHEN row_count > 0 THEN 'PASS' ELSE 'FAIL' END AS test_status
FROM TableCounts
ORDER BY table_name;

-- Test 2: dimension business-key uniqueness and null-key exceptions.
SELECT 'Customers.customer_id' AS tested_key,
       SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_key_rows,
       (SELECT COUNT(*) FROM
          (SELECT customer_id FROM stg.Customers WHERE customer_id IS NOT NULL
           GROUP BY customer_id HAVING COUNT(*) > 1) d) AS duplicate_key_groups
FROM stg.Customers
UNION ALL
SELECT 'Products.product_id',
       SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END),
       (SELECT COUNT(*) FROM
          (SELECT product_id FROM stg.Products WHERE product_id IS NOT NULL
           GROUP BY product_id HAVING COUNT(*) > 1) d)
FROM stg.Products
UNION ALL
SELECT 'Stores.store_id',
       SUM(CASE WHEN store_id IS NULL THEN 1 ELSE 0 END),
       (SELECT COUNT(*) FROM
          (SELECT store_id FROM stg.Stores WHERE store_id IS NOT NULL
           GROUP BY store_id HAVING COUNT(*) > 1) d)
FROM stg.Stores
UNION ALL
SELECT 'Regions.region_id',
       SUM(CASE WHEN region_id IS NULL THEN 1 ELSE 0 END),
       (SELECT COUNT(*) FROM
          (SELECT region_id FROM stg.Regions WHERE region_id IS NOT NULL
           GROUP BY region_id HAVING COUNT(*) > 1) d)
FROM stg.Regions;

-- Test 3: invalid product economics and missing price/cost values.
SELECT
    SUM(CASE WHEN product_retail_price IS NULL THEN 1 ELSE 0 END) AS null_retail_prices,
    SUM(CASE WHEN product_cost IS NULL THEN 1 ELSE 0 END) AS null_product_costs,
    SUM(CASE WHEN product_retail_price < 0 THEN 1 ELSE 0 END) AS negative_retail_prices,
    SUM(CASE WHEN product_cost < 0 THEN 1 ELSE 0 END) AS negative_product_costs,
    SUM(CASE WHEN product_cost > product_retail_price THEN 1 ELSE 0 END) AS cost_above_list_price
FROM stg.Products;

-- Test 4: sales foreign-key coverage. A non-zero count indicates unmatched source rows.
WITH AllSales AS
(
    SELECT transaction_date, product_id, customer_id, store_id FROM stg.Transactions1997
    UNION ALL
    SELECT transaction_date, product_id, customer_id, store_id FROM stg.Transactions1998
)
SELECT
    SUM(CASE WHEN transaction_date IS NULL THEN 1 ELSE 0 END) AS null_transaction_dates,
    SUM(CASE WHEN c.customer_id IS NULL THEN 1 ELSE 0 END) AS unmatched_customer_rows,
    SUM(CASE WHEN p.product_id IS NULL THEN 1 ELSE 0 END) AS unmatched_product_rows,
    SUM(CASE WHEN s.store_id IS NULL THEN 1 ELSE 0 END) AS unmatched_store_rows
FROM AllSales t
LEFT JOIN stg.Customers c ON t.customer_id = c.customer_id
LEFT JOIN stg.Products p ON t.product_id = p.product_id
LEFT JOIN stg.Stores s ON t.store_id = s.store_id;

-- Test 5: returns have valid quantities and dimension references.
SELECT
    SUM(CASE WHEN return_date IS NULL THEN 1 ELSE 0 END) AS null_return_dates,
    SUM(CASE WHEN quantity IS NULL OR quantity <= 0 THEN 1 ELSE 0 END) AS invalid_quantities,
    SUM(CASE WHEN p.product_id IS NULL THEN 1 ELSE 0 END) AS unmatched_product_rows,
    SUM(CASE WHEN s.store_id IS NULL THEN 1 ELSE 0 END) AS unmatched_store_rows
FROM stg.Returns r
LEFT JOIN stg.Products p ON r.product_id = p.product_id
LEFT JOIN stg.Stores s ON r.store_id = s.store_id;

-- Test 6: the analytics view must preserve the combined source row count.
-- A mismatch can reveal duplicate dimension keys multiplying rows.
SELECT
    (SELECT COUNT_BIG(*) FROM stg.Transactions1997)
      + (SELECT COUNT_BIG(*) FROM stg.Transactions1998) AS source_rows,
    (SELECT COUNT_BIG(*) FROM analytics.vw_SalesLines) AS view_rows,
    CASE WHEN
      (SELECT COUNT_BIG(*) FROM stg.Transactions1997)
      + (SELECT COUNT_BIG(*) FROM stg.Transactions1998)
      = (SELECT COUNT_BIG(*) FROM analytics.vw_SalesLines)
      THEN 'PASS' ELSE 'FAIL' END AS test_status;

-- Test 7: gross-profit arithmetic and missing-value exceptions.
SELECT
    SUM(CASE WHEN product_retail_price IS NULL OR product_cost IS NULL THEN 1 ELSE 0 END)
        AS rows_missing_economic_inputs,
    SUM(CASE WHEN unit_gross_profit <>
        CAST(product_retail_price - product_cost AS DECIMAL(14,2))
        THEN 1 ELSE 0 END) AS gross_profit_mismatches
FROM analytics.vw_SalesLines;

-- Test 8: calendar key uniqueness and source date coverage.
SELECT
    SUM(CASE WHEN [date] IS NULL THEN 1 ELSE 0 END) AS null_calendar_dates,
    (SELECT COUNT(*) FROM
        (SELECT [date] FROM stg.Calendar WHERE [date] IS NOT NULL
         GROUP BY [date] HAVING COUNT(*) > 1) d) AS duplicate_calendar_dates
FROM stg.Calendar;

SELECT
    MIN(transaction_date) AS first_transaction_date,
    MAX(transaction_date) AS last_transaction_date,
    COUNT_BIG(*) AS total_sales_rows,
    (SELECT COUNT_BIG(*)
     FROM analytics.vw_SalesLines v2
     WHERE v2.transaction_date IS NOT NULL
       AND NOT EXISTS
           (SELECT 1 FROM stg.Calendar c
            WHERE c.[date] = CAST(v2.transaction_date AS DATE)))
        AS sales_dates_missing_from_calendar
FROM analytics.vw_SalesLines v;
GO
