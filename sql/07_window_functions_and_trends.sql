/*
Advanced T-SQL: LAG, running totals, moving averages, ranking and subqueries.
*/
USE MavenMarketAnalytics;
GO

-- 1. Month-over-month revenue and percentage change
WITH Monthly AS
(
    SELECT sales_month, gross_revenue, gross_profit
    FROM analytics.vw_MonthlySales
),
WithPrevious AS
(
    SELECT
        sales_month,
        gross_revenue,
        gross_profit,
        LAG(gross_revenue) OVER (ORDER BY sales_month) AS previous_month_revenue
    FROM Monthly
)
SELECT
    sales_month,
    gross_revenue,
    previous_month_revenue,
    gross_revenue - previous_month_revenue AS revenue_change,
    CAST(
        (gross_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0) AS DECIMAL(10,4)
    ) AS mom_growth_pct
FROM WithPrevious
ORDER BY sales_month;

-- 2. Running revenue and three-month moving average
SELECT
    sales_month,
    gross_revenue,
    SUM(gross_revenue) OVER
        (ORDER BY sales_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
        AS cumulative_revenue,
    AVG(gross_revenue) OVER
        (ORDER BY sales_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
        AS rolling_3_month_avg_revenue
FROM analytics.vw_MonthlySales
ORDER BY sales_month;

-- 3. Rank products within each brand by gross profit
WITH ProductProfit AS
(
    SELECT
        product_brand,
        product_id,
        product_name,
        SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2))) AS gross_profit
    FROM analytics.vw_SalesLines
    GROUP BY product_brand, product_id, product_name
)
SELECT
    product_brand,
    product_id,
    product_name,
    gross_profit,
    DENSE_RANK() OVER
        (PARTITION BY product_brand ORDER BY gross_profit DESC) AS brand_profit_rank
FROM ProductProfit
ORDER BY product_brand, brand_profit_rank;

-- 4. Subquery: products generating above-average gross profit
WITH ProductProfit AS
(
    SELECT
        product_id,
        product_name,
        SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2))) AS gross_profit
    FROM analytics.vw_SalesLines
    GROUP BY product_id, product_name
)
SELECT *
FROM ProductProfit
WHERE gross_profit > (SELECT AVG(gross_profit) FROM ProductProfit)
ORDER BY gross_profit DESC;

-- 5. Store ranking by gross margin, with revenue included for context
WITH StoreMetrics AS
(
    SELECT
        store_id,
        store_name,
        SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS revenue,
        SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2))) AS gross_profit
    FROM analytics.vw_SalesLines
    GROUP BY store_id, store_name
)
SELECT
    store_id,
    store_name,
    revenue,
    gross_profit,
    CAST(gross_profit / NULLIF(revenue, 0) AS DECIMAL(10,4)) AS gross_margin_pct,
    RANK() OVER
        (ORDER BY gross_profit / NULLIF(revenue, 0) DESC) AS margin_rank
FROM StoreMetrics
ORDER BY margin_rank;
GO
