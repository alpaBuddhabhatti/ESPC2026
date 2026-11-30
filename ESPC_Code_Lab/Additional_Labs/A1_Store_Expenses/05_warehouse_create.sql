-- Warehouse T-SQL, first creation only.
CREATE TABLE gold.store_expenses_monthly AS SELECT store_id, DATEFROMPARTS(YEAR(expense_date),MONTH(expense_date),1) AS expense_month, CAST(SUM(amount) AS DECIMAL(18,4)) AS total_expense, COUNT(*) AS expense_count FROM [lh_espc26_retail].silver.store_expenses GROUP BY store_id,DATEFROMPARTS(YEAR(expense_date),MONTH(expense_date),1);
SELECT SUM(total_expense) AS total_expense FROM gold.store_expenses_monthly;
