SELECT assert_true(COUNT(*)=8 AND COUNT(_source_version)=2,'Unexpected Bronze') FROM bronze.store_expenses;
SELECT assert_true(COUNT(*)=1,'Original version missing') FROM bronze.store_expenses WHERE expense_id=1001 AND _source_version IS NULL AND CAST(amount AS DECIMAL(18,4))=1200;
SELECT assert_true(COUNT(*)=7 AND COUNT(DISTINCT expense_id)=7 AND SUM(amount)=5700,'Unexpected Silver') FROM silver.store_expenses;
SELECT assert_true(COUNT(*)=1,'Updated expense missing') FROM silver.store_expenses WHERE expense_id=1001 AND amount=1400 AND CAST(_source_version AS BIGINT)=1;
SELECT assert_true(COUNT(*)=1,'New expense missing') FROM silver.store_expenses WHERE expense_id=1007 AND amount=500;
SELECT assert_true(COUNT(*)=0,'Unexpected quarantine') FROM quarantine.store_expenses;
SELECT assert_true(COUNT(*)=1,'Unexpected successful file audit') FROM audit.ingestion_runs WHERE config_id=114 AND source_file='store_expenses_20261201_090000.csv' AND status='Succeeded';
SELECT * FROM audit.ingestion_counts WHERE config_id=114;
SELECT assert_true(COUNT(*)=0,'Duplicate key/version') FROM (SELECT expense_id,COALESCE(CAST(_source_version AS BIGINT),0) AS v FROM bronze.store_expenses GROUP BY expense_id,COALESCE(CAST(_source_version AS BIGINT),0) HAVING COUNT(*)>1) d;
