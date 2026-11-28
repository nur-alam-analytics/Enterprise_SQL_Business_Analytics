/*
Data quality audit: run after CSV import and before creating analytics views.
Review every result set. A non-zero exception count requires investigation.
*/
USE MavenMarketAnalytics;
GO

-- 1. Row counts
SELECT 'Customers' AS table_name, COUNT_BIG(*) AS rows_loaded FROM stg.Customers
UNION ALL SELECT 'Products', COUNT_BIG(*) FROM stg.Products
UNION ALL SELECT 'Regions', COUNT_BIG(*) FROM stg.Regions
UNION ALL SELECT 'Stores', COUNT_BIG(*) FROM stg.Stores
UNION ALL SELECT 'Calendar', COUNT_BIG(*) FROM stg.Calendar
UNION ALL SELECT 'Transactions1997', COUNT_BIG(*) FROM stg.Transactions1997
UNION ALL SELECT 'Transactions1998', COUNT_BIG(*) FROM stg.Transactions1998
UNION ALL SELECT 'Returns', COUNT_BIG(*) FROM stg.Returns;

-- 2. Duplicate business keys in dimensions
SELECT customer_id, COUNT(*) AS duplicate_count
FROM stg.Customers
GROUP BY customer_id HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS duplicate_count
FROM stg.Products
GROUP BY product_id HAVING COUNT(*) > 1;

SELECT store_id, COUNT(*) AS duplicate_count
FROM stg.Stores
GROUP BY store_id HAVING COUNT(*) > 1;

SELECT region_id, COUNT(*) AS duplicate_count
FROM stg.Regions
GROUP BY region_id HAVING COUNT(*) > 1;

-- 3. Missing critical values
SELECT
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_ids,
    SUM(CASE WHEN first_name IS NULL AND last_name IS NULL THEN 1 ELSE 0 END) AS missing_both_names
FROM stg.Customers;

SELECT
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS null_product_ids,
    SUM(CASE WHEN product_retail_price IS NULL THEN 1 ELSE 0 END) AS null_retail_prices,
    SUM(CASE WHEN product_cost IS NULL THEN 1 ELSE 0 END) AS null_product_costs,
    SUM(CASE WHEN product_retail_price < 0 THEN 1 ELSE 0 END) AS negative_retail_prices,
    SUM(CASE WHEN product_cost < 0 THEN 1 ELSE 0 END) AS negative_product_costs
FROM stg.Products;

-- 4. Referential integrity: transactions with missing dimension keys
WITH AllSales AS
(
    SELECT * FROM stg.Transactions1997
    UNION ALL
    SELECT * FROM stg.Transactions1998
)
SELECT
    SUM(CASE WHEN c.customer_id IS NULL THEN 1 ELSE 0 END) AS unmatched_customer_rows,
    SUM(CASE WHEN p.product_id IS NULL THEN 1 ELSE 0 END) AS unmatched_product_rows,
    SUM(CASE WHEN s.store_id IS NULL THEN 1 ELSE 0 END) AS unmatched_store_rows
FROM AllSales t
LEFT JOIN stg.Customers c ON t.customer_id = c.customer_id
LEFT JOIN stg.Products p ON t.product_id = p.product_id
LEFT JOIN stg.Stores s ON t.store_id = s.store_id;

-- 5. Invalid date / quantity checks
WITH AllSales AS
(
    SELECT * FROM stg.Transactions1997
    UNION ALL
    SELECT * FROM stg.Transactions1998
)
SELECT
    SUM(CASE WHEN transaction_date IS NULL THEN 1 ELSE 0 END) AS null_transaction_dates,
    SUM(CASE WHEN stock_date IS NULL THEN 1 ELSE 0 END) AS null_stock_dates,
    SUM(CASE WHEN stock_date > transaction_date THEN 1 ELSE 0 END) AS stock_after_sale_rows
FROM AllSales;

SELECT
    SUM(CASE WHEN return_date IS NULL THEN 1 ELSE 0 END) AS null_return_dates,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END) AS null_quantities,
    SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS nonpositive_quantities
FROM stg.Returns;

-- 6. Store-to-region integrity
SELECT s.store_id, s.region_id
FROM stg.Stores s
LEFT JOIN stg.Regions r ON s.region_id = r.region_id
WHERE r.region_id IS NULL;
GO
