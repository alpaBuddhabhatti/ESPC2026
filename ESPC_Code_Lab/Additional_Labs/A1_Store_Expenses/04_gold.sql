-- Warehouse T-SQL preview; no Lakehouse Gold is created.
SELECT store_id, DATEFROMPARTS(YEAR(expense_date),MONTH(expense_date),1) AS expense_month, CAST(SUM(amount) AS DECIMAL(18,4)) AS total_expense, COUNT(*) AS expense_count FROM [lh_espc26_retail].silver.store_expenses GROUP BY store_id,DATEFROMPARTS(YEAR(expense_date),MONTH(expense_date),1);
