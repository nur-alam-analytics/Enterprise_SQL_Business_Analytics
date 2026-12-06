# Enterprise SQL Business Analytics | Maven Market

**SQL Server portfolio project** demonstrating advanced SQL, relational data modelling, data quality checks, customer analytics, cohort retention, RFM segmentation, sales performance and product profitability.

> **Important:** Maven Market is a fictional retail business and the dataset is historical (1997–1998). This is a portfolio case study, not a claim about a real operating company. Do not present calculated findings as current market facts.

## Business brief

You are a data analyst supporting Maven Market's commercial leadership. Management wants reliable answers to questions about revenue, gross profit, product performance, store performance, customer value, repeat purchasing and retention.

This project turns eight source CSV files into a reusable SQL Server analytics layer and a set of management-ready queries.

## Why this dataset?

The source contains customer, product, store, region, calendar, transaction and return data. Product records include retail price and product cost, enabling gross-profit calculations. The transaction files cover 1997 and 1998.

Dataset repository: https://github.com/UsmanNiazi/Maven-Datasets

Download these eight CSV files:
- `MavenMarket_Customers.csv`
- `MavenMarket_Products.csv`
- `MavenMarket_Regions.csv`
- `MavenMarket_Stores.csv`
- `MavenMarket_Calendar.csv`
- `MavenMarket_Transactions_1997.csv`
- `MavenMarket_Transactions_1998.csv`
- `MavenMarket_Returns_1997-1998.csv`

## Technology

- Microsoft SQL Server 2019+ (SQL Server 2017+ should work for most scripts)
- SQL Server Management Studio (SSMS)
- T-SQL
- GitHub for version control

## Repository structure

```text
Enterprise-SQL-Business-Analytics/
├── README.md
├── sql/
│   ├── 00_create_database_and_schemas.sql
│   ├── 01_create_staging_tables.sql
│   ├── 02_data_quality_audit.sql
│   ├── 03_analytics_views.sql
│   ├── 04_executive_kpis.sql
│   ├── 05_customer_rfm_and_cohorts.sql
│   ├── 06_product_store_profitability.sql
│   ├── 07_window_functions_and_trends.sql
│   ├── 08_validation_tests.sql
│   └── 09_performance_indexes.sql
└── docs/
    ├── BUSINESS_QUESTIONS.md
    ├── DATA_DICTIONARY.md
    ├── ASSUMPTIONS_AND_LIMITATIONS.md
    └── PORTFOLIO_PRESENTATION.md
```

## Setup instructions

### Step 1 — Install SQL Server and SSMS

Install SQL Server Developer Edition or Express and SQL Server Management Studio. Create or connect to a local SQL Server instance.

### Step 2 — Download the CSVs

Download the eight CSV files from the dataset repository above. Keep the original filenames and place them in one folder, for example:

`C:\\Data\\MavenMarket\\`

Do not upload the CSVs to GitHub unless the dataset licence and source terms permit redistribution. Linking to the original source is sufficient.

### Step 3 — Create the database and tables

1. Open SSMS and connect to your SQL Server instance.
2. Open and execute `sql/00_create_database_and_schemas.sql`.
3. Open and execute `sql/01_create_staging_tables.sql`.

**Important:** `01_create_staging_tables.sql` is a one-time staging reset/setup script. It drops and recreates the staging tables. A safety guard now stops it if those tables already exist. Do not remove that guard or reset the tables after importing data unless you intend to reload all eight source CSVs.

### Step 4 — Import the CSV files into staging tables

Use the SSMS **Import Data** wizard (not the simplified Import Flat File wizard if it creates a new table rather than mapping to an existing one).

For each CSV:
1. Right-click the `MavenMarketAnalytics` database.
2. Select **Tasks → Import Data**.
3. Choose **Flat File Source** if available, or the appropriate flat-file/CSV source.
4. Select the source CSV and confirm that the first row contains column names.
5. Set the destination to SQL Server and choose the existing staging table listed below.
6. Map source columns to matching destination columns.
7. Check date and decimal conversions before completing the import.

| CSV file | Destination table |
|---|---|
| Customers | `stg.Customers` |
| Products | `stg.Products` |
| Regions | `stg.Regions` |
| Stores | `stg.Stores` |
| Calendar | `stg.Calendar` |
| Transactions 1997 | `stg.Transactions1997` |
| Transactions 1998 | `stg.Transactions1998` |
| Returns | `stg.Returns` |

If the wizard proposes a different source header, inspect the CSV header and map the equivalent field. Do not silently discard columns. Column names with spaces in the calendar file are expected and are handled in the staging table.

### Step 5 — Run scripts in order

Execute scripts in this order:
1. `02_data_quality_audit.sql`
2. `03_analytics_views.sql`
3. `04_executive_kpis.sql`
4. `05_customer_rfm_and_cohorts.sql`
5. `06_product_store_profitability.sql`
6. `07_window_functions_and_trends.sql`
7. `08_validation_tests.sql`
8. `09_performance_indexes.sql`

Run each script in SSMS with `MavenMarketAnalytics` selected. Read the output and investigate any failed validation before publishing results.

## What this project demonstrates

| Skill | Evidence |
|---|---|
| SQL DDL | Database, schemas, staging tables |
| Data ingestion | Eight source CSVs loaded to staging |
| Data quality | Null, duplicate, orphan-key and range checks |
| Joins | Fact-to-dimension joins across six subject areas |
| CTEs | Reusable analytical query pipelines |
| Subqueries | Customer and product filtering |
| Window functions | Ranking, running totals, LAG, cohort month |
| Aggregations | Revenue, cost, gross profit, margin |
| RFM | Recency, frequency, monetary value and segments |
| Cohort analysis | Monthly acquisition cohorts and retention |
| Performance | Targeted indexes and execution-plan review |

## Business questions answered

See `docs/BUSINESS_QUESTIONS.md` for the full question catalogue.

## Important metric definitions

- **Gross revenue:** Sum of the listed retail price for each transaction row.
- **Product cost / COGS:** Sum of the listed product cost for each transaction row.
- **Gross profit:** Gross revenue minus product cost.
- **Gross margin:** Gross profit divided by gross revenue.
- **Transaction row:** The source transaction files do not expose a conventional order/transaction ID in the documented field list. The analysis therefore treats each row as one sold product unit/line and uses row counts as transaction-line counts, not unique orders.
- **Customer purchase frequency:** Number of transaction rows for a customer, not necessarily number of distinct shopping baskets.
- **RFM monetary value:** Sum of gross revenue at listed retail price.
- **Cohort retention:** A customer is retained in a month if at least one transaction row exists in that month.
- **Return-adjusted estimates:** Returns are recorded separately and do not identify the original customer transaction. Return-adjusted product/store metrics are therefore estimates, not exact order-level net sales.

## Portfolio publication checklist

Before publishing:
- Execute all scripts against your own SQL Server database.
- Capture genuine SSMS result screenshots.
- Record row counts and data-quality findings from your actual run.
- Add a short analysis of the real results; do not invent KPI values.
- Add your GitHub profile and LinkedIn links.
- Never claim a script was tested or a result was observed unless you ran it.

## Suggested CV bullet

Built an end-to-end SQL Server retail analytics project using eight relational datasets, applying T-SQL joins, CTEs, window functions, data-quality validation, RFM segmentation, monthly cohort retention and product/store gross-profit analysis to create a reusable business reporting layer.

## Author

Nur A Alam — Data Science | Business Analytics | SQL | Python | Machine Learning

GitHub: https://github.com/nur-alam-analytics
