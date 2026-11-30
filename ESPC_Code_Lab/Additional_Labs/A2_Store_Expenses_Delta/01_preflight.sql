DESCRIBE TABLE config.ingestion_sources_incremental;
SELECT * FROM config.ingestion_sources_incremental ORDER BY load_order;
DESCRIBE TABLE bronze.store_expenses;
DESCRIBE TABLE bronze.refunds;
SELECT assert_true(COUNT(*)=6,'Unexpected Bronze baseline') FROM bronze.store_expenses;
SELECT assert_true(COUNT(*)=6 AND COUNT(DISTINCT expense_id)=6 AND SUM(amount)=5000,'Unexpected Silver baseline') FROM silver.store_expenses;
SELECT assert_true(COUNT(*)=0,'Incremental conflict') FROM config.ingestion_sources_incremental WHERE config_id=114 OR source_name='store_expenses' OR target_table='store_expenses';
SELECT * FROM audit.ingestion_runs WHERE config_id=114;
