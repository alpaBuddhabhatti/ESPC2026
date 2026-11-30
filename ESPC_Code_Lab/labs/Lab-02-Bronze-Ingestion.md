---
title: Lab 2 - Build Metadata-Driven Bronze Ingestion
description: Use Microsoft Fabric Data Factory to load retail files and test ingestion auditing
author: Alpa Buddhabhatti
ms.date: 2026-11-27
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - Data Factory
  - Bronze
  - metadata-driven ingestion
estimated_reading_time: 20
---

## Objective

Build one metadata-driven pipeline that loads the active retail CSV sources into
Bronze, records success and failure statuses, and stores successful copy counts.
Optionally test a missing-file failure after the initial load succeeds.

## Prerequisites

* Your development workspace and `lh_espc26_retail` Lakehouse from Labs 0 and 1
* The retail source files and `ingestion_config.csv` in your Lakehouse
* Permission to run the pipeline and use a Spark notebook in your workspace

## Get the Lab 2 files

1. Download the [setup notebook](../notebooks/nb_espc26_retail_bronze_setup.ipynb)
   to your computer. Keep its `.ipynb` extension.
2. Download the supplied [pl_espc26_ingest_retail.zip](../pipeline_templates/pl_espc26_ingest_retail.zip).
   A local export is present in the workshop folder, but its clean-workspace
   import has not been validated. Keep the approved file as a `.zip` for
   the Fabric import.
3. Locate both files before continuing. If either file is unavailable, ask
   for the workshop materials. Do not use another attendee's pipeline.

> [!IMPORTANT]
> The setup notebook was tested in a fresh workspace. The current Copy-based
> pipeline export, including the later filename check, has not been tested
> end to end there. A template can contain another workspace's Lakehouse and
> connection identifiers. Do not run it until every reference has been rebound
> to your resources and validated. The 30 November DEV definition has no `PromoteStagedToBronze` activity. An older attendee ZIP may still contain it; remove it only if present and disconnected. If you cannot verify the references or remove that activity,
> record Lab 2 as blocked.
>
> The existing pipeline also replaces the Bronze table schema on full loads.
> Do not run it when you need to preserve the existing schema. A data-only
> full-load implementation is still required and has not been tested.

## Before you run anything

* Run the setup notebook once for your new Lakehouse. Do not rerun it to
  reset tables or clear audit history. If it fails, inspect the error and
  existing tables before taking further action.
* Run the ingestion pipeline once for the initial load. Do not repeatedly
  rerun it to refresh the screen or check progress; use the **Output** tab
  and refresh the run status instead. Run it again only when a later test
  step explicitly instructs you to do so.
* Use only your own development workspace, Lakehouse, and online connection.
  Wait for one pipeline run to finish before starting another.
* A successful filename is skipped only after its matching success audit is
  visible to the SQL analytics endpoint. The same filename is skipped even if
  its contents have changed; the pipeline does not discover new filenames
  automatically.
* An eligible `full` load replaces the target table's data and schema. An
  incremental load appends and may duplicate rows if replayed. Never use
  these exercises against shared or production data.
* After Lab 02_1 appends changes, do not rerun this full-load pipeline to
  reset Bronze: it can overwrite the existing data and schema. The updated
  Lab 3 notebook passed a standalone DEV run against the current history;
  the updated DEV parent pipeline and Silver activity also succeeded.

## Core execution order

1. Create your authenticated Lakehouse connection.
2. Import and run the setup notebook. It creates and populates configuration; no manual INSERT is needed.
3. Import the pipeline ZIP, check activity bindings, validate and run.
4. Check the eleven Bronze counts. Replay and missing-file tests are optional.

Fabric generates IDs automatically. Select resources in the portal; never manually replace GUIDs.

## Create your Lakehouse connection

1. In Fabric, open **Settings** > **Manage connections and gateways**, and
   select **New connection**.
2. Select **Lakehouse**. If prompted, select your development workspace and
   `lh_espc26_retail`.
3. Name the connection `ESPC26_RetailLakehouse_Conn_<suffix>`, using your
   workspace suffix. Select **OAuth 2.0** and sign in with your own account.
4. Set the privacy level to **Organizational** and select **Navigate using
   full hierarchy**. Leave the gateway, V-Order compression, SQL analytics
   endpoint synchronization, code-first access, and **Disable AI context
   storage** options unchecked.
5. Save the connection and confirm its status is **Online**. If sign-in is
   blocked, allow popups for `app.powerbi.com` and retry **Edit credentials**.
   Do not use another attendee's connection.

## Prepare the control and audit tables

The [setup notebook](../notebooks/nb_espc26_retail_bronze_setup.ipynb) is
for a new attendee Lakehouse. Do not use it to reset an existing workshop or
production Lakehouse.
It creates the configuration and audit tables and loads the source settings;
the pipeline uses those tables to decide what to load and where to log results.

1. In your development workspace, select **More** (...) > **Import** >
   **Notebook** > **From this computer**. Select **Upload**, and choose the
   downloaded setup notebook.
2. Open the notebook. Select **Add data items** > **From OneLake catalog**.
   Select `lh_espc26_retail` in your workspace and select **Add**. In the
   explorer, open its **More options** menu and select **Set as default
   lakehouse**.
3. Check that the notebook points to your Lakehouse and that
   `Files/source/retail/ingestion_config.csv` is present.
4. Select **Run all** or run the cells in order using the run button beside
   each cell. Wait for the output and check each cell for an error. The setup
   checks for existing Bronze targets and refuses to replace existing
   configuration or log tables. The counts table is created only if absent.
5. Confirm the notebook reports 13 configuration rows and 11 active rows.
   If a cell fails, stop and inspect the error and existing tables. The setup
   is not transactional, so a partially created table may need review; do not
   delete tables or rerun blindly.

## Prepare the pipeline

The 30 November DEV definition confirms the six data-access activities listed below. This is a definition review, not a clean-workspace test of the existing ZIP.

The [audit contract](../Metadata%20and%20Pipeline%20Audit%20Contract.md)
describes the intended control and audit tables. The required setup creates
`config.ingestion_sources` with 13 configuration rows and the two audit tables,
without overwriting existing tables or audit history. The eleven active rows
are CSV sources; the Excel and API examples remain inactive.

The required pipeline reads the configuration with `ReadConfig`, filters
active rows with `FilterActive`, and processes them sequentially in
`ForEachSource`. After each successful `CopyCsvToBronze`, it writes source
and sink counts to `audit.ingestion_counts` and a status record to
`audit.ingestion_runs`. Failure paths write a failure status to the log table.
If an audit destination is unavailable, inspect Fabric monitoring; the
unavailable table cannot record its own failure.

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

### Import and rebind the pipeline

1. In your development workspace, create a **Data pipeline** named
   `pl_espc26_ingest_retail`. Start with a blank pipeline: importing a
   template into a pipeline with existing activities can create name
   collisions.
2. On the pipeline **Home** ribbon, select **Import** and choose
   `pl_espc26_ingest_retail.zip`. In the template preview, select your own
   online `ESPC26_RetailLakehouse_Conn_<suffix>` when prompted. Select your
   workspace's `lh_espc26_retail` for the Lakehouse parameter and complete
   the import.
3. Open `ForEachSource`. If `PromoteStagedToBronze` appears in the loop,
   remove that activity. It is not part of the Copy-based design. Do not
   delete the notebook or Lakehouse data.
4. Open `ReadConfig` > **Settings**. Select your online Lakehouse
   connection, your development workspace, and your `lh_espc26_retail`.
   Check its query and **First row only** setting in the next section.
5. In `ForEachSource`, open `CopyCsvToBronze` and check both **Source** and
   **Destination**. Select your own Lakehouse connection, workspace, and
   Lakehouse on both sides. Keep the existing dynamic filename, path,
   target schema, and target table expressions.
6. In the same loop, check the **Source** and **Destination** connections
   for each of these Copy activities. Rebind both sides to your Lakehouse
   and online connection without replacing their existing queries, mappings,
   or dynamic expressions:

   * `WriteSuccessCounts`: destination `audit.ingestion_counts`
   * `WriteSuccessAudit`: destination `audit.ingestion_runs`
   * `WriteCopyFailureLog`: destination `audit.ingestion_runs`
   * `WriteCountFailureLog`: destination `audit.ingestion_runs`

7. Check the pipeline for references to another workspace, Lakehouse,
   connection, or notebook. Run **Validate**, resolve any errors, and save.
   The template parameter alone does not update every source binding. Do not
   run if any reference remains unclear or points outside your workspace.

To edit an activity, select its box on the pipeline canvas, then select the
named tab, such as **Settings**, **Source**, or **Destination**, in the
activity pane. To see the activities inside `ForEachSource`, open the loop.
Return to the main canvas after checking the loop.

Do not edit connection IDs in Notepad as a substitute for checking each
binding in Fabric. The template includes workspace and Lakehouse references
as well as connection IDs.

### Skip previously processed files

In `ReadConfig`, choose your online Lakehouse connection, select **T-SQL
Query (Preview)**, clear **First row only**, and verify the query is:

```sql
SELECT c.*
FROM config.ingestion_sources AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM audit.ingestion_runs AS r
    WHERE r.config_id = c.config_id
      AND r.source_file = c.source_file
      AND r.target_schema = c.target_schema
      AND r.target_table = c.target_table
      AND r.status = 'Succeeded'
)
```

Save the pipeline. This query skips a configured filename only when a matching
successful audit record exists. `FilterActive` then excludes inactive rows.
The query uses exact names, not prefix discovery. To ingest a new file, update
the configuration with its exact filename. Changed content under the same name
is skipped. Run one pipeline at a time; a copy that succeeds but fails to write
its success audit can be retried. SQL endpoint synchronization delays can also
affect the check, so this is not an exactly-once guarantee.

The following expressions describe parts of the design, not a complete
pipeline definition. Do not create a pipeline from these expressions alone.

### Dynamic expressions

Use the following expressions with the activity names above:

```text
FilterActive items: @activity('ReadConfig').output.value
FilterActive condition: @equals(toLower(string(item().is_active)),'true')
ForEachSource items: @activity('FilterActive').output.value
Source file: @item().source_file
Target schema: @item().target_schema
Target table: @item().target_table
```

The current pipeline processes active CSV configurations; it does not implement
an Excel or API format switch.

## Run a prepared pipeline

Only continue when a verified setup and pipeline are available in your own
workspace. Check that the pipeline points to your Lakehouse and connection.
Confirm all active rows use `full` before running: full loads replace both data
and schema. An incremental load appends and replaying its input can duplicate
rows. Never run this exercise against shared or production data.

1. In your development workspace, open `pl_espc26_ingest_retail`.
2. Select **Run** > **Save and run**. In the pipeline's **Output** tab, find
   the run and record its run ID in the audit workbook. Refresh the output
   until the run shows **Succeeded**, **Failed**, or **Cancelled**.
3. Select the run or its activity details to inspect `ReadConfig`,
   `FilterActive`, `ForEachSource`, and the individual copy and audit
   activities. Record any failure and its activity error.
4. To query results, return to your workspace and select **New item** >
   **Notebook**. Add `lh_espc26_retail` as the default Lakehouse using the
   notebook's Lakehouse explorer. Add a code cell, paste the following query,
   replace only `YOUR_SUCCESS_RUN_ID` with the recorded ID, keeping the
   single quotation marks, and run the cell:

   ```sql
   %%sql
   SELECT r.pipeline_run_id, r.config_id, r.source_name, r.status,
          r.start_time_utc, r.end_time_utc, c.rows_read, c.rows_copied
   FROM audit.ingestion_runs r
   LEFT JOIN audit.ingestion_counts c
     ON r.pipeline_run_id = c.pipeline_run_id AND r.config_id = c.config_id
   WHERE r.pipeline_run_id = 'YOUR_SUCCESS_RUN_ID'
   ORDER BY r.config_id;
   ```

5. Compare the output with the expected counts below. In another notebook
   cell, use `%%sql` followed by, for example,
   `SELECT COUNT(*) AS rows_in_bronze FROM bronze.orders;`. Repeat for each
   target table to compare its count with the expected Bronze counts and audit records.
6. **Optional replay check:** Run the pipeline again after the successful audit records are visible to
   the SQL analytics endpoint. Check that `FilterActive` has no active items
   and no source copies run. A skipped source creates no new audit record;
   use the first run ID when reviewing the successful load.

## Pipeline flow

**Architecture reference:** Metadata-driven Bronze ingestion pipeline (see workshop presentation).

## Validate the successful run

Compare your results with the expected Bronze counts below:

| Bronze table                   | Expected rows |
|--------------------------------|--------------:|
| `bronze.orders`                |           120 |
| `bronze.order_items`           |           120 |
| `bronze.products`              |             4 |
| `bronze.customers`             |            60 |
| `bronze.stores`                |             3 |
| `bronze.inventory`             |             6 |
| `bronze.returns`               |             2 |
| `bronze.return_items`          |             2 |
| `bronze.refunds`               |             2 |
| `bronze.inventory_adjustments` |             1 |
| `bronze.campaigns`             |             1 |

Confirm that your run succeeded, each active source has a terminal success
record with start and end times in `audit.ingestion_runs`, and its read and
copied counts in `audit.ingestion_counts` match the expected Bronze counts and Bronze
table. Correlate records using `pipeline_run_id` and `config_id`; the current
implementation does not populate a separate numeric `audit_id`.

> [!IMPORTANT]
> In the example workspace, all eleven targets were checked for populated
> lineage after a successful full-load run. Check `_source_file`,
> `_ingestion_timestamp`, and `_pipeline_run_id` in your own targets. The
> fresh-workspace pipeline import and run remain unverified.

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

## Lab exit checkpoint

Before continuing, confirm:

* The initial normal run succeeded and the configuration points to `orders.csv`. If the optional failure test was performed, restoration and subsequent normal run must also succeed.
* All eleven Bronze tables and their counts match the expected Bronze counts.
* Each Bronze table contains populated lineage columns.
* Success records and counts match by run ID and configuration ID.
* If performed, the optional replay and controlled failure checks are recorded; otherwise mark them not run.

If a pipeline run exceeds the workshop time, use a prepared Bronze checkpoint
in your own Lakehouse if provided. Record that the pipeline and any incomplete
tests were not validated.

## Expected result and verification

**Expected result:** The initial full load places all eleven source tables in
Bronze with lineage and successful ingestion audit records. The row counts in
the table above apply to the original snapshot, before Lab 02_1.

1. In `pl_espc26_ingest_retail`, open **Output** and select the initial run.
   Confirm it succeeded and inspect its source copy and audit activities.
   Record the run ID; a successful overall status alone does not establish
   the copied row counts.
2. In a notebook attached to your `lh_espc26_retail`, run the audit query in
   **Run a prepared pipeline** using that run ID. Compare each source's
   `rows_read` and `rows_copied` with the expected Bronze counts and the Bronze count table
   above. Run the provided Bronze count query for each target.
3. Inspect sample rows in each Bronze table for populated `_source_file`,
   `_ingestion_timestamp`, and `_pipeline_run_id`. If you performed the
   controlled failure test, also verify restoration and record its actual
   outcome using the steps above.
4. Record unperformed or inconclusive replay and failure checks as **not
   run** or **blocked**. Do not mark the pipeline as validated based on a
   prepared fallback alone. After the incremental handoff, do not rerun this
   full-load pipeline against the incremental Bronze tables.


Next after successful initial ingestion: [Lab 3 — Silver](Lab-03-Silver-Transformation.md). Lab 2.1 is an optional later extension.
