-- Spark SQL. Run Bronze section after copy; Silver section after Silver notebook.
SELECT assert_true(COUNT(*)=6,'Expected six Bronze rows') FROM bronze.store_expenses;
SELECT * FROM audit.ingestion_runs WHERE config_id=14;
SELECT * FROM audit.ingestion_counts WHERE config_id=14;
-- Silver section
SELECT assert_true(COUNT(*)=6 AND COUNT(DISTINCT expense_id)=6 AND SUM(amount)=5000,'Unexpected Silver baseline') FROM silver.store_expenses;
SELECT assert_true(COUNT(*)=0,'Unexpected quarantine') FROM quarantine.store_expenses;
