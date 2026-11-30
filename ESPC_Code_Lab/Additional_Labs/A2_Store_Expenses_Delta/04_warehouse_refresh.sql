-- Warehouse T-SQL. Verify source total 5700 before transaction.
SELECT SUM(amount) FROM [lh_espc26_retail].silver.store_expenses;
-- Execute transaction only after confirming source.
BEGIN TRANSACTION;
DELETE FROM gold.store_expenses_monthly;
INSERT INTO gold.store_expenses_monthly (store_id,expense_month,total_expense,expense_count)
SELECT store_id,DATEFROMPARTS(YEAR(expense_date),MONTH(expense_date),1),CAST(SUM(amount) AS DECIMAL(18,4)),COUNT(*) FROM [lh_espc26_retail].silver.store_expenses GROUP BY store_id,DATEFROMPARTS(YEAR(expense_date),MONTH(expense_date),1);
COMMIT TRANSACTION;
SELECT SUM(total_expense) FROM gold.store_expenses_monthly;
