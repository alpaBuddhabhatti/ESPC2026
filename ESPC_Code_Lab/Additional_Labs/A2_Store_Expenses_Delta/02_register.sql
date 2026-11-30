-- Spark SQL. Match existing version type; skip ALTER if column exists.
ALTER TABLE bronze.store_expenses ADD COLUMNS (_source_version STRING);
SELECT assert_true(COUNT(*)=6 AND COUNT(_source_version)=0,'Baseline versions must be null') FROM bronze.store_expenses;
UPDATE config.ingestion_sources SET is_active=false,updated_at_utc=current_timestamp() WHERE config_id=14 AND source_name='store_expenses';
SELECT assert_true(COUNT(*)=1,'Full load must be disabled') FROM config.ingestion_sources WHERE config_id=14 AND source_name='store_expenses' AND is_active=false;
-- Check live schema before insert; DEV export does not contain DDL.
INSERT INTO config.ingestion_sources_incremental (config_id,source_name,source_type,source_path,target_schema,target_table,load_type,file_prefix,load_order,is_active)
VALUES (114,'store_expenses','FILE','Files/BO1/store_expenses','bronze','store_expenses','incremental','store_expenses_',140,true);
SELECT * FROM config.ingestion_sources_incremental WHERE config_id=114;
