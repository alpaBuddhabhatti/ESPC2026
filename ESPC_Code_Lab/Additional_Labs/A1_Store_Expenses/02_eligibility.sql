-- Lakehouse SQL endpoint. Mirrors DEV lookup + active filter; do not hide unexpected active sources.
SELECT c.* FROM config.ingestion_sources c WHERE c.is_active=1 AND NOT EXISTS
(SELECT 1 FROM audit.ingestion_runs r WHERE r.config_id=c.config_id AND r.source_file=c.source_file AND r.target_schema=c.target_schema AND r.target_table=c.target_table AND r.status='Succeeded');
