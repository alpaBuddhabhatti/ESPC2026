-- Spark SQL; repeat after delta.
CREATE SCHEMA IF NOT EXISTS gold;
CREATE OR REPLACE TABLE gold.store_expenses_monthly USING DELTA AS
SELECT store_id,trunc(expense_date,'MM') AS expense_month,CAST(SUM(amount) AS DECIMAL(18,4)) AS total_expense,COUNT(*) AS expense_count FROM silver.store_expenses GROUP BY store_id,trunc(expense_date,'MM');
SELECT * FROM gold.store_expenses_monthly ORDER BY store_id;
