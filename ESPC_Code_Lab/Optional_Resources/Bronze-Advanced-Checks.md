# Optional Bronze troubleshooting and replay

## Optional extension: Test a missing-source failure

This exercise temporarily changes only the orders configuration, not the
source file. Use your own workshop workspace and run it only when no other
pipeline run or user is changing the configuration or Bronze tables. Do not
perform it in a shared or production environment.

> [!CAUTION]
> Ensure the filename check is configured and all eleven normal source
> filenames have successful audit records visible to the SQL analytics
> endpoint before this test. Any other eligible full load replaces its target
> data and schema; an incremental load can append duplicate rows. Restore the
> configuration even if the test fails or is interrupted.

1. In your Lakehouse, confirm `Files/source/retail/orders.csv` exists and that
   `Files/source/retail/__espc26_controlled_missing_orders.csv` does not.
   Do not rename or delete either file.
2. Create a separate temporary notebook in your workspace and attach
   `lh_espc26_retail` as its default Lakehouse. Run this PySpark cell to check
   that exactly one active orders configuration points to `orders.csv` and
   that every active source is a full load:

   ```python
   %%pyspark
   config = spark.table("config.ingestion_sources")
   orders = config.where("source_name = 'orders' AND is_active = true").collect()
   assert len(orders) == 1 and orders[0]["source_file"] == "orders.csv", "Check the orders configuration before continuing"
   assert orders[0]["source_path"] == "Files/source/retail", "Check the orders source path before continuing"
   assert config.where("is_active = true AND (load_type IS NULL OR lower(trim(load_type)) <> 'full')").count() == 0, "All active sources must be full loads for this test"
   print("Orders config_id:", orders[0]["config_id"])
   ```

3. Run this cell to change that one filename and purge deletion vectors from
   the active table files. Keep the notebook open for restoration:

   ```python
   %%pyspark
   assert spark.sql("SELECT count(*) AS n FROM config.ingestion_sources WHERE source_name = 'orders' AND is_active = true AND source_file = 'orders.csv'").first().n == 1
   spark.sql("UPDATE config.ingestion_sources SET source_file = '__espc26_controlled_missing_orders.csv' WHERE source_name = 'orders' AND is_active = true AND source_file = 'orders.csv'")
   spark.sql("REORG TABLE config.ingestion_sources APPLY (PURGE)")
   spark.sql("SELECT config_id, source_name, source_file, is_active FROM config.ingestion_sources WHERE source_name = 'orders'").show(truncate=False)
   ```

   Confirm the active orders row now shows the temporary filename. If the
   update or reorganization fails, do not run the pipeline; follow the restore
   step below and check the notebook error.

4. Run `pl_espc26_ingest_retail` and record its run ID. In **Output**, verify
   `ReadConfig` succeeds and the orders `CopyCsvToBronze` fails because the
   specified file is missing. Expand the loop activity details to see the
   failure log. The other ten previously successful files should be skipped.
   If `ReadConfig` fails or the
   run remains in progress, restore the configuration using step 6 after
   `ReadConfig` has finished or the run has stopped. Do not start another run
   until the current run has stopped.
5. After the run completes, query both audit tables in a Spark SQL notebook
   cell. Replace `YOUR_FAILURE_RUN_ID` with the run ID from step 4:

   ```sql
   %%sql
   SELECT pipeline_run_id, config_id, source_name, source_file, status, start_time_utc,
          end_time_utc, error_code, error_message
   FROM audit.ingestion_runs
   WHERE pipeline_run_id = 'YOUR_FAILURE_RUN_ID'
   ORDER BY config_id;
   ```

   ```sql
   %%sql
   SELECT pipeline_run_id, config_id, source_name, rows_read, rows_copied, recorded_at_utc
   FROM audit.ingestion_counts
   WHERE pipeline_run_id = 'YOUR_FAILURE_RUN_ID'
   ORDER BY config_id;
   ```

   Check for an orders `Failed` log with its IDs and timestamps and no orders
   success-count row. The ten already processed sources should have no new
   logs or counts for this run. The failure message may direct you to Fabric
   activity details rather than include the underlying error. The expected
   overall run status is **Failed**. This failure test has not yet been
   verified with the filename check; record the actual outcome and inspect
   activity errors if it differs.

6. Restore the orders configuration even if the test did not complete:

   ```python
   %%pyspark
   current = spark.sql("SELECT source_file FROM config.ingestion_sources WHERE source_name = 'orders' AND is_active = true").collect()
   assert len(current) == 1 and current[0]["source_file"] in ("orders.csv", "__espc26_controlled_missing_orders.csv"), "Unexpected orders configuration; inspect it before changing anything"
   spark.sql("UPDATE config.ingestion_sources SET source_file = 'orders.csv' WHERE source_name = 'orders' AND is_active = true AND source_file = '__espc26_controlled_missing_orders.csv'")
   spark.sql("REORG TABLE config.ingestion_sources APPLY (PURGE)")
   restored = spark.sql("SELECT config_id, source_file, is_active FROM config.ingestion_sources WHERE source_name = 'orders' AND is_active = true").collect()
   assert len(restored) == 1 and restored[0]["source_file"] == "orders.csv"
   print([row.asDict() for row in restored])
   ```

   The reorganization addresses a deletion-vector read error observed after
   Spark updates in this environment. It does not run `VACUUM`. If restoration
   or reorganization fails, stop and resolve the error before rerunning.
7. Once the test run has stopped and restoration is confirmed, verify the
   original successful orders audit is visible to the SQL analytics endpoint.
   Rerun the pipeline only if the overwrite conditions above still hold.
   Verify the pipeline succeeds without copying the previously processed
   files. Record both run IDs and outcomes.


### Understand the pipeline activities

The pipeline uses one loop for all active files. The extra activities record
counts and errors; they are not separate ingestion pipelines.

| Activity | Purpose |
|---|---|
| `ReadConfig` | Reads configuration rows, excluding filenames already recorded as successful. |
| `FilterActive` | Keeps only active configuration rows. |
| `ForEachSource` | Processes the remaining sources one at a time. |
| `CaptureCopyStart` | Records the start time for the current source. |
| `CopyCsvToBronze` | Copies the current CSV to its configured Bronze table and adds lineage fields. |
| `WriteSuccessCounts` | After a successful copy, writes its rows read and copied to `audit.ingestion_counts`. |
| `WriteSuccessAudit` | After the counts are written, records success in `audit.ingestion_runs`. |
| `MarkCopyFailure` | Marks the pipeline failure flag when a source copy fails. |
| `WriteCopyFailureLog` | Records the copy failure in `audit.ingestion_runs`. |
| `MarkCopyLogFailure` | Marks the failure flag if the copy failure log cannot be written. |
| `MarkCountFailure` | Marks the failure flag if the counts cannot be written. |
| `WriteCountFailureLog` | Records the count-write failure in `audit.ingestion_runs`. |
| `MarkCountLogFailure` | Marks the failure flag if the count failure log cannot be written. |
| `MarkSuccessLogFailure` | Marks the failure flag if the success audit cannot be written. |
| `FailIfAnySourceFailed` | After a successful loop, checks the failure flag. |
| `ReportLoadFailure` | Fails the pipeline when the failure flag is set. |

An earlier pipeline export contained the two-audit-table design and the
filename check below, but retained system-generated workspace, Lakehouse, and connection
identifiers from the exporting environment, including references outside the Lakehouse template parameter.
The ZIP is in the sibling `pipeline_templates` folder. Verify the supplied template and rebind all
references before running; the wrong bindings can target another environment.

