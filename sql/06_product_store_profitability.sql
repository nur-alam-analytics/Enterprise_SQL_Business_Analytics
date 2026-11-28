/*
Product and store gross-profit analysis.
Return-adjusted figures are explicitly estimates because the source returns
file has no original transaction/customer key.
*/
USE MavenMarketAnalytics;
GO

-- 1. Product performance
SELECT
    product_id,
    product_brand,
    product_name,
    COUNT_BIG(*) AS units_sold_proxy,
    SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS gross_revenue,
    SUM(CAST(product_cost AS DECIMAL(18,2))) AS cogs,
    SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2))) AS gross_profit,
    CAST(
        SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2)))
        / NULLIF(SUM(CAST(product_retail_price AS DECIMAL(18,2))), 0)
        AS DECIMAL(10,4)
    ) AS gross_margin_pct
FROM analytics.vw_SalesLines
WHERE product_id IS NOT NULL
GROUP BY product_id, product_brand, product_name
ORDER BY gross_profit DESC;

-- 2. Store performance and revenue per square foot
WITH StoreSales AS
(
    SELECT
        store_id,
        store_name,
        store_city,
        store_state,
        store_country,
        COUNT_BIG(*) AS sales_line_count,
        SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS revenue,
        SUM(CAST(product_retail_price - product_cost AS DECIMAL(18,2))) AS gross_profit
    FROM analytics.vw_SalesLines
    GROUP BY store_id, store_name, store_city, store_state, store_country
)
SELECT
    ss.*,
    s.total_sqft,
    CAST(ss.revenue / NULLIF(CAST(s.total_sqft AS DECIMAL(18,2)), 0) AS DECIMAL(12,2))
        AS revenue_per_sqft,
    CAST(ss.gross_profit / NULLIF(CAST(s.total_sqft AS DECIMAL(18,2)), 0) AS DECIMAL(12,2))
        AS gross_profit_per_sqft
FROM StoreSales ss
LEFT JOIN stg.Stores s ON ss.store_id = s.store_id
ORDER BY gross_profit DESC;

-- 3. Return volume by product and store
SELECT
    r.product_id,
    p.product_name,
    r.store_id,
    s.store_name,
    SUM(r.quantity) AS returned_units,
    MIN(r.return_date) AS first_return_date,
    MAX(r.return_date) AS last_return_date
FROM stg.Returns r
LEFT JOIN stg.Products p ON r.product_id = p.product_id
LEFT JOIN stg.Stores s ON r.store_id = s.store_id
GROUP BY r.product_id, p.product_name, r.store_id, s.store_name
ORDER BY returned_units DESC;

-- 4. Estimated return-adjusted product economics.
-- Assumption: returned units are valued at current/list retail price and product cost.
-- This is NOT exact net revenue because returns are not linked to original sale rows.
WITH SalesByProductStore AS
(
    SELECT
        product_id,
        store_id,
        SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS gross_revenue,
        SUM(CAST(product_cost AS DECIMAL(18,2))) AS gross_cogs,
        COUNT_BIG(*) AS sold_unit_rows
    FROM analytics.vw_SalesLines
    WHERE product_id IS NOT NULL AND store_id IS NOT NULL
    GROUP BY product_id, store_id
),
ReturnsByProductStore AS
(
    SELECT product_id, store_id, SUM(quantity) AS returned_units
    FROM stg.Returns
    GROUP BY product_id, store_id
)
SELECT
    s.product_id,
    p.product_name,
    s.store_id,
    st.store_name,
    s.sold_unit_rows,
    COALESCE(r.returned_units, 0) AS returned_units,
    s.gross_revenue,
    s.gross_cogs,
    CAST(COALESCE(r.returned_units, 0) * p.product_retail_price AS DECIMAL(18,2))
        AS estimated_return_value,
    CAST(COALESCE(r.returned_units, 0) * p.product_cost AS DECIMAL(18,2))
        AS estimated_returned_cogs,
    CAST(s.gross_revenue -
        COALESCE(r.returned_units, 0) * p.product_retail_price AS DECIMAL(18,2))
        AS estimated_net_revenue,
    CAST((s.gross_revenue - s.gross_cogs) -
        COALESCE(r.returned_units, 0) * (p.product_retail_price - p.product_cost)
        AS DECIMAL(18,2)) AS estimated_net_gross_profit
FROM SalesByProductStore s
LEFT JOIN ReturnsByProductStore r
    ON s.product_id = r.product_id AND s.store_id = r.store_id
LEFT JOIN stg.Products p ON s.product_id = p.product_id
LEFT JOIN stg.Stores st ON s.store_id = st.store_id
ORDER BY estimated_net_gross_profit DESC;
GO
