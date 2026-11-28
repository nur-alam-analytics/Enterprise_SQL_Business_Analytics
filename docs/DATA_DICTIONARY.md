# Data Dictionary

The staging tables are designed around the Maven Market CSV field set. Check the downloaded CSV headers before import; source copies can vary in naming or formatting.

## Main tables

| Table | Grain | Important fields |
|---|---|---|
| Customers | One row per customer | customer_id, name, demographics, member_card |
| Products | One row per product | product_id, product_name, product_brand, product_retail_price, product_cost |
| Stores | One row per store | store_id, region_id, store_name, location, total_sqft |
| Regions | One row per region | region_id, sales_district, sales_region |
| Calendar | One row per date | date, month, quarter, year |
| Transactions1997 | One product transaction row | transaction_date, product_id, customer_id, store_id |
| Transactions1998 | One product transaction row | transaction_date, product_id, customer_id, store_id |
| Returns | One return record / product-store-date combination | return_date, product_id, store_id, quantity |

## Derived metrics

| Metric | Definition |
|---|---|
| Gross revenue | Sum of product_retail_price across sales rows |
| COGS | Sum of product_cost across sales rows |
| Gross profit | Gross revenue minus COGS |
| Gross margin | Gross profit divided by gross revenue |
| Sales line count | Count of transaction rows |
| Active customers | Distinct customer IDs in the period |
| RFM recency | Days since most recent purchase as of day after last sale |
| RFM frequency | Number of source sales rows per customer |
| RFM monetary | Sum of listed retail prices per customer |
| Cohort month | Calendar month of a customer's first recorded sale |
| Retention | Customer has at least one sales row in a later cohort month |

## Schema note

Some CSVs may include additional columns such as derived names, addresses or product flags. The staging design keeps the fields needed for this SQL case study. If your downloaded header differs, map the equivalent source field or adjust the staging definition rather than dropping information without review.
