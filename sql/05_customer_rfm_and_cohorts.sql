/*
Customer analytics:
A. RFM segmentation
B. Monthly acquisition cohorts and retention
C. Repeat-purchase summary

RFM monetary value uses gross retail revenue. Frequency is the number of
source transaction rows because a conventional order ID is not available.
*/
USE MavenMarketAnalytics;
GO

-- A. RFM table using a reproducible analysis date based on the latest sale date.
DECLARE @AsOfDate DATE =
(
    SELECT DATEADD(DAY, 1, MAX(transaction_date))
    FROM analytics.vw_SalesLines
);

WITH CustomerMetrics AS
(
    SELECT
        customer_id,
        MAX(transaction_date) AS last_purchase_date,
        COUNT_BIG(*) AS purchase_line_frequency,
        SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS monetary_value
    FROM analytics.vw_SalesLines
    WHERE customer_id IS NOT NULL
      AND transaction_date IS NOT NULL
      AND product_retail_price IS NOT NULL
    GROUP BY customer_id
),
RfmScores AS
(
    SELECT
        customer_id,
        last_purchase_date,
        DATEDIFF(DAY, last_purchase_date, @AsOfDate) AS recency_days,
        purchase_line_frequency,
        monetary_value,
        6 - NTILE(5) OVER
            (ORDER BY DATEDIFF(DAY, last_purchase_date, @AsOfDate) ASC) AS recency_score,
        6 - NTILE(5) OVER
            (ORDER BY purchase_line_frequency DESC) AS frequency_score,
        6 - NTILE(5) OVER
            (ORDER BY monetary_value DESC) AS monetary_score
    FROM CustomerMetrics
)
SELECT
    customer_id,
    last_purchase_date,
    recency_days,
    purchase_line_frequency,
    monetary_value,
    recency_score,
    frequency_score,
    monetary_score,
    recency_score + frequency_score + monetary_score AS rfm_total_score,
    CASE
        WHEN recency_score >= 4 AND frequency_score >= 4 AND monetary_score >= 4
            THEN 'Champions'
        WHEN recency_score >= 3 AND frequency_score >= 3
            THEN 'Loyal Customers'
        WHEN recency_score >= 4 AND frequency_score <= 2
            THEN 'Recent Customers'
        WHEN recency_score <= 2 AND frequency_score >= 3
            THEN 'At Risk'
        WHEN recency_score = 1 AND frequency_score = 1
            THEN 'Lost / Hibernating'
        ELSE 'Needs Attention'
    END AS customer_segment
INTO #RFM
FROM RfmScores;

SELECT *
FROM #RFM
ORDER BY rfm_total_score DESC, monetary_value DESC;

-- Segment-level summary
SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    SUM(monetary_value) AS segment_revenue,
    AVG(monetary_value) AS avg_customer_revenue,
    AVG(CAST(recency_days AS DECIMAL(10,2))) AS avg_recency_days
FROM #RFM
GROUP BY customer_segment
ORDER BY segment_revenue DESC;

DROP TABLE #RFM;
GO

-- B. Monthly cohort retention matrix.
WITH CustomerActivity AS
(
    SELECT DISTINCT
        customer_id,
        DATEFROMPARTS(YEAR(transaction_date), MONTH(transaction_date), 1) AS activity_month
    FROM analytics.vw_SalesLines
    WHERE customer_id IS NOT NULL
      AND transaction_date IS NOT NULL
),
CustomerCohorts AS
(
    SELECT
        customer_id,
        MIN(activity_month) AS cohort_month
    FROM CustomerActivity
    GROUP BY customer_id
),
CohortActivity AS
(
    SELECT
        ca.customer_id,
        cc.cohort_month,
        ca.activity_month,
        DATEDIFF(MONTH, cc.cohort_month, ca.activity_month) AS cohort_index
    FROM CustomerActivity ca
    INNER JOIN CustomerCohorts cc
        ON ca.customer_id = cc.customer_id
),
CohortSizes AS
(
    SELECT cohort_month, COUNT(*) AS cohort_size
    FROM CustomerCohorts
    GROUP BY cohort_month
),
Retention AS
(
    SELECT
        cohort_month,
        cohort_index,
        COUNT(DISTINCT customer_id) AS retained_customers
    FROM CohortActivity
    GROUP BY cohort_month, cohort_index
)
SELECT
    r.cohort_month,
    r.cohort_index,
    cs.cohort_size,
    r.retained_customers,
    CAST(1.0 * r.retained_customers / NULLIF(cs.cohort_size, 0) AS DECIMAL(10,4)) AS retention_rate
FROM Retention r
INNER JOIN CohortSizes cs ON r.cohort_month = cs.cohort_month
ORDER BY r.cohort_month, r.cohort_index;
GO

-- C. Repeat-purchase summary by customer.
WITH CustomerOrders AS
(
    SELECT
        customer_id,
        COUNT_BIG(*) AS purchase_lines,
        COUNT(DISTINCT CAST(transaction_date AS DATE)) AS active_purchase_days,
        MIN(transaction_date) AS first_purchase,
        MAX(transaction_date) AS last_purchase,
        SUM(CAST(product_retail_price AS DECIMAL(18,2))) AS lifetime_revenue
    FROM analytics.vw_SalesLines
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT
    CASE WHEN active_purchase_days > 1 THEN 'Repeat buyer'
         ELSE 'One-day buyer' END AS purchase_group,
    COUNT(*) AS customer_count,
    SUM(lifetime_revenue) AS group_revenue,
    AVG(lifetime_revenue) AS avg_customer_revenue,
    AVG(CAST(purchase_lines AS DECIMAL(18,2))) AS avg_purchase_lines
FROM CustomerOrders
GROUP BY CASE WHEN active_purchase_days > 1 THEN 'Repeat buyer'
              ELSE 'One-day buyer' END;
GO
