-- Warehouse T-SQL. Verify source total 5700 before transaction.
SELECT SUM(total_expense) FROM [lh_espc26_retail].[gold].[store_expenses_monthly];
-- Execute transaction only after confirming source.
BEGIN TRANSACTION;
DELETE FROM gold.store_expenses_monthly;
INSERT INTO gold.store_expenses_monthly (store_id,expense_month,total_expense,expense_count)
SELECT store_id,expense_month,total_expense,expense_count FROM [lh_espc26_retail].[gold].[store_expenses_monthly];
COMMIT TRANSACTION;
SELECT SUM(total_expense) FROM gold.store_expenses_monthly;
