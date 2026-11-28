/*
Executive KPI queries.
Run after analytics views are created.
*/
USE MavenMarketAnalytics;
GO

-- 1. Overall performance
SELECT
    COUNT_BIG(*) AS sales_line_count,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT product_id) AS products_sold,
    COUNT(DISTINCT store_id) AS stores_with_sales,
    SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS gross_revenue,
    SUM(CAST(product_cost AS DECIMAL(18,2))) AS cost_of_goods_sold,
    SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2))) AS gross_profit,
    CAST(
        SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2)))
        / NULLIF(SUM(CAST(product_retail_price AS DECIMAL(18,2))), 0)
        AS DECIMAL(10,4)
    ) AS gross_margin_pct
FROM analytics.vw_SalesLines
WHERE product_retail_price IS NOT NULL AND product_cost IS NOT NULL;

-- 2. Performance by year
SELECT
    YEAR(transaction_date) AS sales_year,
    COUNT_BIG(*) AS sales_lines,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS revenue,
    SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2))) AS gross_profit
FROM analytics.vw_SalesLines
GROUP BY YEAR(transaction_date)
ORDER BY sales_year;

-- 3. Performance by region
SELECT
    COALESCE(sales_region, 'Unknown') AS sales_region,
    COUNT_BIG(*) AS sales_lines,
    COUNT(DISTINCT customer_id) AS customers,
    SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS revenue,
    SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2))) AS gross_profit,
    CAST(
        SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2)))
        / NULLIF(SUM(CAST(product_retail_price AS DECIMAL(18,2))), 0)
        AS DECIMAL(10,4)
    ) AS gross_margin_pct
FROM analytics.vw_SalesLines
GROUP BY COALESCE(sales_region, 'Unknown')
ORDER BY revenue DESC;

-- 4. Performance by membership card
SELECT
    COALESCE(member_card, 'Unknown') AS member_card,
    COUNT_BIG(*) AS sales_lines,
    COUNT(DISTINCT customer_id) AS customers,
    SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS revenue,
    AVG(CAST(product_retail_price AS DECIMAL(18,2))) AS average_line_value
FROM analytics.vw_SalesLines
GROUP BY COALESCE(member_card, 'Unknown')
ORDER BY revenue DESC;

-- 5. Revenue and profit by month
SELECT
    sales_month,
    sales_line_count,
    active_customers,
    gross_revenue,
    cost_of_goods_sold,
    gross_profit,
    CAST(gross_profit / NULLIF(gross_revenue, 0) AS DECIMAL(10,4)) AS gross_margin_pct
FROM analytics.vw_MonthlySales
ORDER BY sales_month;
GO
