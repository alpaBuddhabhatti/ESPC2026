-- Run in wh_espc26_retail. Verify the Lakehouse SQL endpoint is synced and accessible in the same workspace.
-- Replace lh_espc26_retail if the SQL endpoint name differs. First run only; existing tables must be refreshed deliberately.
CREATE SCHEMA gold;
CREATE TABLE gold.dim_date AS SELECT * FROM [lh_espc26_retail].[gold].[dim_date];
CREATE TABLE gold.dim_store AS SELECT * FROM [lh_espc26_retail].[gold].[dim_store];
CREATE TABLE gold.dim_product AS SELECT * FROM [lh_espc26_retail].[gold].[dim_product];
CREATE TABLE gold.dim_customer AS SELECT * FROM [lh_espc26_retail].[gold].[dim_customer];
CREATE TABLE gold.fact_sales AS SELECT * FROM [lh_espc26_retail].[gold].[fact_sales];
CREATE TABLE gold.fact_returns AS SELECT * FROM [lh_espc26_retail].[gold].[fact_returns];
CREATE TABLE gold.fact_refunds AS SELECT * FROM [lh_espc26_retail].[gold].[fact_refunds];
CREATE TABLE gold.inventory_health AS SELECT * FROM [lh_espc26_retail].[gold].[inventory_health];
CREATE TABLE gold.sales_variance AS SELECT * FROM [lh_espc26_retail].[gold].[sales_variance];
CREATE TABLE gold.return_performance AS SELECT * FROM [lh_espc26_retail].[gold].[return_performance];
