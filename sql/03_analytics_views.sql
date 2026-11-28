/*
Create reusable views over the imported staging data.
The source transaction grain is one product row, not a documented order ID.
*/
USE MavenMarketAnalytics;
GO

CREATE OR ALTER VIEW analytics.vw_SalesLines
AS
WITH SalesUnion AS
(
    SELECT transaction_date, stock_date, product_id, customer_id, store_id, '1997' AS source_year
    FROM stg.Transactions1997
    UNION ALL
    SELECT transaction_date, stock_date, product_id, customer_id, store_id, '1998' AS source_year
    FROM stg.Transactions1998
)
SELECT
    t.transaction_date,
    t.stock_date,
    t.product_id,
    t.customer_id,
    t.store_id,
    t.source_year,
    p.product_brand,
    p.product_name,
    p.product_sku,
    p.product_retail_price,
    p.product_cost,
    CAST(p.product_retail_price - p.product_cost AS DECIMAL(14,2)) AS unit_gross_profit,
    CAST(
        CASE WHEN p.product_retail_price = 0 THEN NULL
             ELSE (p.product_retail_price - p.product_cost) / p.product_retail_price
        END AS DECIMAL(12,4)
    ) AS unit_gross_margin,
    s.store_name,
    s.store_type,
    s.store_city,
    s.store_state,
    s.store_country,
    s.region_id,
    r.sales_district,
    r.sales_region,
    c.member_card,
    c.gender,
    c.education,
    c.occupation,
    c.yearly_income
FROM SalesUnion t
LEFT JOIN stg.Products p ON t.product_id = p.product_id
LEFT JOIN stg.Stores s ON t.store_id = s.store_id
LEFT JOIN stg.Regions r ON s.region_id = r.region_id
LEFT JOIN stg.Customers c ON t.customer_id = c.customer_id;
GO

CREATE OR ALTER VIEW analytics.vw_MonthlySales
AS
SELECT
    DATEFROMPARTS(YEAR(transaction_date), MONTH(transaction_date), 1) AS sales_month,
    COUNT_BIG(*) AS sales_line_count,
    COUNT(DISTINCT customer_id) AS active_customers,
    SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS gross_revenue,
    SUM(CAST(product_cost AS DECIMAL(18,2))) AS cost_of_goods_sold,
    SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2))) AS gross_profit
FROM analytics.vw_SalesLines
WHERE transaction_date IS NOT NULL
  AND product_retail_price IS NOT NULL
  AND product_cost IS NOT NULL
GROUP BY DATEFROMPARTS(YEAR(transaction_date), MONTH(transaction_date), 1);
GO

CREATE OR ALTER VIEW analytics.vw_CustomerFirstPurchase
AS
SELECT
    customer_id,
    MIN(transaction_date) AS first_purchase_date,
    DATEFROMPARTS(YEAR(MIN(transaction_date)), MONTH(MIN(transaction_date)), 1) AS cohort_month
FROM analytics.vw_SalesLines
WHERE customer_id IS NOT NULL
  AND transaction_date IS NOT NULL
GROUP BY customer_id;
GO
