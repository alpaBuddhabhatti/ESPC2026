-- Warehouse T-SQL, first creation only, after endpoint sync.
CREATE TABLE gold.store_expenses_monthly AS SELECT store_id,expense_month,total_expense,expense_count FROM [lh_espc26_retail].[gold].[store_expenses_monthly];
SELECT SUM(total_expense) AS total_expense FROM gold.store_expenses_monthly;
