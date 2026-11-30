-- Spark SQL, one statement per cell. Stop on any error.
SELECT assert_true(COUNT(*)=0,'Ingestion config conflict') FROM config.ingestion_sources WHERE config_id=14 OR source_name='store_expenses' OR (target_schema='bronze' AND target_table='store_expenses');
SELECT assert_true(COUNT(*)=0,'Existing expense metadata') FROM config.transformation_tables WHERE table_name='store_expenses';
SELECT assert_true(COUNT(*)=0,'Existing expense columns') FROM config.transformation_columns WHERE table_name='store_expenses';
SELECT assert_true(COUNT(*)=0,'Existing expense rules') FROM config.transformation_rules WHERE table_name='store_expenses';
SELECT assert_true(COUNT(*)=1,'Active stores parent missing') FROM config.transformation_tables WHERE table_name='stores' AND is_active=true;
INSERT INTO config.ingestion_sources (config_id,source_name,source_type,file_format,source_file,source_path,target_schema,target_table,load_type,is_active,load_order,expected_row_count,effective_from,effective_to,created_at_utc,updated_at_utc,delimiter,has_header,encoding,worksheet_name,excel_range,api_base_url,api_endpoint,api_method,api_connection_name,api_auth_type,api_headers_json,api_query_params_json,api_request_body_json,api_response_root,api_pagination_type,api_page_size,api_next_page_field,api_timeout_seconds,api_retry_count)
VALUES (14,'store_expenses','FILE','csv','store_expenses.csv','Files/source/retail','bronze','store_expenses','full',true,140,6,NULL,NULL,current_timestamp(),current_timestamp(),',',true,'UTF-8',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL);
INSERT INTO config.transformation_tables (table_name,source_schema,source_table,target_schema,target_table,key_strategy,business_key,duplicate_action,load_mode,delete_policy,load_order,is_active) VALUES ('store_expenses','bronze','store_expenses','silver','store_expenses','business_key','expense_id','quarantine_all','snapshot_merge','retain',120,true);
INSERT INTO config.transformation_columns (table_name,source_column,target_column,target_type,is_required,normalize,source_format,currency,is_active) VALUES
('store_expenses','expense_id','expense_id','bigint',true,'trim','plain',NULL,true),
('store_expenses','store_id','store_id','bigint',true,'trim','plain',NULL,true),
('store_expenses','expense_date','expense_date','date',true,'trim','yyyy-MM-dd',NULL,true),
('store_expenses','expense_type','expense_type','string',true,'lower',NULL,NULL,true),
('store_expenses','amount','amount','decimal(18,4)',true,'trim','plain','GBP',true);
INSERT INTO config.transformation_rules (table_name,rule_type,column_name,parent_table,parent_column,is_active) VALUES
('store_expenses','foreign_key','store_id','stores','store_id',true),
('store_expenses','nonnegative','amount',NULL,NULL,true),
('store_expenses','positive','expense_id',NULL,NULL,true);
