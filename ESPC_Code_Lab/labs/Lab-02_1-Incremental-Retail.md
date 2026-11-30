---
title: Lab 02_1 - Incremental Retail Ingestion
description: Exercise new and changed retail records after the initial Bronze load
author: Alpa Buddhabhatti
ms.date: 2026-11-27
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - incremental ingestion
  - retail
  - Bronze
estimated_reading_time: 30
---

## Before starting

Optional advanced exercise only. Complete the core route through Lab 6 (or record unavailable optional capabilities), and save the clean Lab 4 benchmark first. Do not rerun the full-load pipeline after appending changes. Import the child before binding it in the parent; select your own resources through Fabric, not JSON GUID replacement. Refresh Silver, operational Gold and Warehouse copies before retesting agents. The exported parent is older than the live DEV implementation; do not assume it includes downstream notebook activities.

## Required files and configuration

Use the two existing ZIPs in [pipeline_templates](../pipeline_templates/): `pl_espc26_ingest_retail_Lab_2_1.zip` (parent) and `pl_espc26_ingest_retail_Lab_2_1_chid.zip` (child; spelling intentional). The latest DEV Git definitions were reviewed on 30 November; these attendee ZIPs have not been compared or re-exported.

1. Complete the initial Bronze, Silver and Gold labs and save the benchmark.
2. In your existing Lakehouse create Files/BO1/orders, Files/BO1/order_items and Files/BO1/refunds. Upload only the three 20261127 CSVs initially.
3. The DEV parent reads **config.ingestion_sources_incremental**, not config.ingestion_sources. The Bronze setup notebook does not create this table. In an existing notebook attached to your Lakehouse, use Spark SQL to create it from the three existing source configurations, only if it does not already exist:

   ```sql
   %%sql
   CREATE TABLE IF NOT EXISTS config.ingestion_sources_incremental USING DELTA AS
   SELECT *, concat(source_name, '_') AS file_prefix FROM config.ingestion_sources
   WHERE source_name IN ('orders','order_items','refunds');

   UPDATE config.ingestion_sources_incremental
   SET source_path = concat('Files/BO1/', source_name),
       load_type = 'incremental', is_active = true;

   SELECT config_id, source_name, source_path, load_type, file_prefix, is_active
   FROM config.ingestion_sources_incremental;
   ```

   Use only a fresh attendee incremental configuration; if the table already exists inspect it before changing it. Expect exactly three active incremental rows, with the original Bronze target schemas and tables. This proposed setup SQL has not been executed in Fabric. Allow SQL endpoint synchronization before running the parent. Do not modify the original full-load configuration.
4. Import the child into a blank pipeline first, then the parent. Select your own Lakehouse and connection. In the child inspect ReadConfig, Get Metadata, CopyCsvToBronze and all four audit Copy activities (both Source and Destination). In the parent inspect ReadConfig and Get Metadata. Select the imported child in Invoke pipeline1. Preserve fileList and sourceConfig parameter expressions and wait-on-completion.
5. Check the parent success branch of FailIfAnySourceFailed. The latest DEV definition contains these notebook activities in order:

   | Activity | Notebook |
   |---|---|
   | TransformBronzeToSilver | nb_espc26_silver_metadata |
   | BuildOperationalGold | nb_espc26_silver_to_gold |
   | EnrichCustomerFeedback | nb_espc26_ai_enrichment |
   | PublishFeedbackGold | nb_espc26_feedback_to_gold |

   If missing from the older ZIP, add the first two activities with success dependencies, or run the notebooks manually after successful ingestion. Add the last two only if AI access and feedback input are available. If already present, rebind to your imported notebooks; do not duplicate them. Attach each notebook to your Lakehouse.
6. Validate and save both pipelines. Check that the parent discovers CSV files from the configured BO1 folders and passes fileList and sourceConfig to the child. The child checks the filename ledger and appends eligible files. Do not run if the imported template differs and cannot be reconciled.

Warehouse copies are not refreshed by these activities. Refresh and reconcile them separately before testing agents. AI failure does not invalidate already successful operational Gold, but the overall pipeline can fail and feedback can be stale.

## Objective

After the initial load in [Lab 2](Lab-02-Bronze-Ingestion.md), process new and
changed retail records without replacing existing Bronze data. Use a separate
pipeline named `pl_espc26_ingest_retail_Lab_2_1`. The intended connected flow is:

```text
Lab 2 initial load
    -> Lab 02_1 incremental Bronze ingestion
    -> Lab 3 Silver validation and current-state processing
    -> Operational Gold
    -> AI feedback enrichment
    -> Gold feedback publication
```

Keep the Lab 2 pipeline and instructions unchanged. After the incremental
handoff, do not rerun its full-load pipeline against these Bronze tables: an
eligible full load can overwrite both the data and schema.

The original business requirement is **BO0** and the new business requirement
is **BO1**. BO0 source files remain in their existing Lab 2 location. The
separate BO1 Lakehouse input folders are:

* `Files/BO1/orders`
* `Files/BO1/order_items`
* `Files/BO1/refunds`

## Retail changes

The supplied examples use the original workshop keys. Each change file contains
a complete record and `_source_version`, a positive integer assigned by the
simulated source for that record. Initial Lab 2 records are logically version
zero. The implementation must preserve this ordering even if files arrive out
of order. The filenames and folder dates are not record versions.

| Change | Example | Expected current Silver state |
|---|---|---|
| New order | Order `1001` for customer `1` at store `1` | One new order |
| New order item | Item `1001` for order `1001`, product `1` | One new order item |
| Refund update | Refund `2` changes from pending to completed | One refund `2`, completed |
| Late delivery | Older pending version of refund `2` arrives later | Refund `2` remains completed |

The files are under [incremental retail examples](../data/incremental/retail/).
The older refund file has version `1`; the completed refund has version `2`.
The original fixture has refund `2` in the pending state.

The original and incremental files must be processed as separate inputs. A
source adapter for a future API, SharePoint list or Dynamics 365 entity must
translate its own change semantics into a supported contract. A checkpoint or
delta token is not automatically a sortable record version, and partial updates
must not be treated as full records.

## Planned end-to-end exercise

Use these steps for a controlled end-to-end exercise in your workshop workspace:

1. Complete Lab 2 and validate its eleven Bronze tables. Record the baseline
   counts before any incremental processing.
2. Deploy and validate the separate incremental pipeline. Configure its input
   folders for BO1 separately from the original Lab 2 files.
3. Deliver the order, order-item and completed-refund examples with
   `20261127` in their filenames to their respective BO1 folders. Confirm the three folder paths in the incremental configuration. Run the parent
   pipeline once; its Silver and Gold activities follow successful source
   processing. If the AI activities are configured, they follow operational
   Gold and publish feedback only after enrichment succeeds.
4. Confirm that the original orders remain, order `1001` and its item each
   appear once, and refund `2` is completed.
5. Optional replay test: Run the new pipeline again without adding files. Confirm that no duplicate
   business records or Bronze versions are added.
6. For a separate late-arrival test, deliver the older refund file with
   `20261126` in its filename to `Files/BO1/refunds`. Keep the configured refunds folder unchanged; the latest DEV parent discovers CSV filenames in that folder. Verify that refund `2` remains completed.
7. Optional isolated failure test: Test a failed run and retry in an isolated workshop workspace. Confirm that
   an interrupted write cannot produce duplicate records when retried.

Replay, late-arrival and interrupted-write checks remain unverified. If a
failure occurs, stop and inspect before attempting a retry.

Baseline and increment files must be immutable. Detecting changed content at an
already successful path and failing for investigation is a future requirement,
not a feature of the current filename check. Run only one incremental pipeline
instance at a time. After a failure, inspect the target and audit before any
retry: a copy may have succeeded before its audit write failed.

## Acceptance checks

* The original `bronze.orders` rows remain available after the increment.
* The new order and its item each have one current Silver row.
* If the optional late-arrival test is performed, both refund changes remain traceable in Bronze; Silver retains the newer
  completed version after the older file arrives.
* If tested, replaying a file or retrying after an interrupted write should not create
  duplicate versions. File audit status alone is not sufficient for this check.
* Duplicate keys with conflicting content at the same version are reported,
  not selected arbitrarily.
* Inventory snapshots remain historical. Gold must select the appropriate
  latest snapshot when reporting current stock.
* Missing records in an incremental file do not imply deletion.
* The updated Gold results are validated separately. The completed refund
  changes the original fixture's pending and completed refund totals.

## Scope and limitations

The examples cover CSV orders, order items and refunds. The implementation
must also preserve the other Lab 2 tables and define their incremental
behavior, including inventory snapshots. API, SharePoint, on-premises and
Dynamics 365 connectors are future extensions, not implemented in this lab.
Do not claim production exactly-once processing or concurrent-run safety from
the workshop file ledger.

## Expected result and verification

**Expected result:** The supplied new order and item are retained alongside the
original records, and Silver shows the latest refund 2 as completed. After the
three `20261127` files have each been copied once, the expected Bronze counts
are 121 orders, 121 order items, and 3 refunds; Silver has 121 orders, 121
order items, and 2 refunds. These values assume the clean original fixture and
no other changes. The older `20261126` refund file, if subsequently copied
once, adds another Bronze refund row but must not change the Silver result.

1. In your DEV workspace, open `pl_espc26_ingest_retail_Lab_2_1` and select
   **Output**. Refresh and open the relevant completed run. Confirm the parent
   status and inspect the three child invocations and `TransformBronzeToSilver`
   activity. Record the run ID and any errors. A successful parent and
   notebook do not by themselves prove that files were copied or skipped.
2. Inspect each child run's activity output and audit records for the exact
   configured filename and copied row count. The three supplied `20261127`
   files each contain one row. A skipped source has no new successful copy
   count; use the corresponding earlier successful run as evidence instead.
   Use the child run ID when filtering audit records if that is the ID
   recorded by the child. Do not run the pipeline again just to inspect it.
   To find the relevant audit evidence, open a notebook attached to your
   Lakehouse and run these read-only cells:

   ```sql
   %%sql
   SELECT pipeline_run_id, config_id, source_name, source_file, status,
          start_time_utc, end_time_utc
   FROM audit.ingestion_runs
   WHERE source_name IN ('orders', 'order_items', 'refunds')
   ORDER BY start_time_utc DESC;
   ```

   ```sql
   %%sql
   SELECT pipeline_run_id, config_id, source_name, source_file,
          rows_read, rows_copied, recorded_at_utc
   FROM audit.ingestion_counts
   WHERE source_name IN ('orders', 'order_items', 'refunds')
   ORDER BY recorded_at_utc DESC;
   ```

   Match the filename, run ID, and configuration ID across the outputs.
   An earlier Lab 2 record for the same source name is not evidence that the
   incremental file was copied.
3. Open a notebook attached to your `lh_espc26_retail`. Run the following
   read-only Spark SQL cell and compare the counts with the phase-specific
   expectations above:

   ```sql
   %%sql
   SELECT 'bronze.orders' AS table_name, COUNT(*) AS row_count FROM bronze.orders
   UNION ALL SELECT 'bronze.order_items', COUNT(*) FROM bronze.order_items
   UNION ALL SELECT 'bronze.refunds', COUNT(*) FROM bronze.refunds
   UNION ALL SELECT 'silver.orders', COUNT(*) FROM silver.orders
   UNION ALL SELECT 'silver.order_items', COUNT(*) FROM silver.order_items
   UNION ALL SELECT 'silver.refunds', COUNT(*) FROM silver.refunds;
   ```

4. In separate notebook cells, check the new keys and refund history:

   ```sql
   %%sql
   SELECT 'silver.orders' AS table_name, COUNT(*) AS matching_rows
   FROM silver.orders WHERE order_id = 1001
   UNION ALL
   SELECT 'silver.order_items', COUNT(*)
   FROM silver.order_items WHERE order_item_id = 1001 AND order_id = 1001;
   ```

   Each count should be **1**. Then run:

   ```sql
   %%sql
   SELECT refund_id, status, _source_version
   FROM bronze.refunds
   WHERE refund_id = 2
   ORDER BY _source_version;
   ```

   ```sql
   %%sql
   SELECT refund_id, status, _source_version
   FROM silver.refunds
   WHERE refund_id = 2;
   ```

   Bronze should retain the original pending row and the completed version 2
   row. If the late file was copied, it should also contain pending version 1.
   Silver should contain exactly one refund 2, `completed`, at version `2`.
   The version queries apply after the versioned incremental files have been
   ingested; a clean initial snapshot may not have that column.
5. Record the actual outputs and any mismatch in the audit workbook. If a
   table or column is missing, verify the attached Lakehouse and that the
   relevant ingestion and Silver activities completed; investigate permissions
   and errors before retrying. If using the SQL analytics endpoint instead of
   a notebook, allow for synchronization delay before concluding data is
   missing. Record replay, late-arrival, failure, retry, and duplicate-version
   checks as **not run** unless each was actually exercised and verified.
