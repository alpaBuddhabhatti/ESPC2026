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

## Status

> [!IMPORTANT]
> The DEV parent has run through Silver, operational Gold, AI enrichment, and
> feedback Gold. Replay, retry, and late-arrival checks remain unverified.
> Do not upload BO1 files to the Lab 2 source folder.

The actual DEV pipeline appended one row for each of orders, order items and
refunds in separate runs. The resulting Bronze counts were 121, 121 and 3,
respectively. The user verified success audit and count entries for all three,
each with one row read and copied, as well as version and lineage values. Refund
2's appended record is completed at version 2. All three source configurations
were restored to active. The subsequent all-active parent run
`fa33ef1a-e48d-4f7b-a682-531440e581a1` succeeded, including three child
invocations. Its status alone does not establish whether files were skipped or
copied.

The DEV parent is `pl_espc26_ingest_retail_Lab_2_1`; its child is
`pl_espc26_ingest_retail_Lab_2_1_chid`.

The parent now includes `TransformBronzeToSilver` in the false branch of
`FailIfAnySourceFailed`, after source processing. It points to the DEV
`nb_espc26_silver_metadata` notebook. The updated DEV parent run
`bdf7b741-d156-4dec-8271-2fb1ec81da83` succeeded, including all three child
invocations and the Silver activity. The run status does not establish whether
files were copied or skipped. A subsequent read-only check found 121 Silver
orders, 121 order items and two refunds, with refund 2 completed at version 2.
All eleven Silver tables had zero null or duplicate business keys and zero
quarantine rows. The earlier standalone notebook run also passed its quality
gates.

The DEV parent definition also includes three success-dependent activities
after Silver: `BuildOperationalGold`, `EnrichCustomerFeedback`, and
`PublishFeedbackGold`. They use `nb_espc26_silver_to_gold`,
`nb_espc26_ai_enrichment`, and `nb_espc26_feedback_to_gold`, respectively.
Fabric validation found no pipeline configuration errors. DEV run
`a5e5aa31-cf2e-4f59-beb0-8519ffe613b2` succeeded with all four notebook
activities. The run status alone does not establish whether source files were
copied or skipped. These additions are not included in the existing local
pipeline export and must be configured and validated in an attendee workspace.

Run only one pipeline or enrichment instance at a time. Operational Gold
finishes before the AI step; if AI fails, the feedback publication is skipped
and an existing feedback Gold table can be stale. Review each activity result
and do not treat AI-generated fields marked `pending` as reviewed. AI calls
consume capacity. Warehouse copies are not refreshed by these activities.

## Configure the Gold and AI handoff

1. Import the three notebooks named above from the `notebooks` folder and
   attach each to your workshop Lakehouse. Upload
   `data/customer_feedback.csv` to `Files/source/retail/`.
2. Open the incremental parent pipeline. In `FailIfAnySourceFailed`, edit
   the **False** activities, which contain `TransformBronzeToSilver`.
3. Add three Notebook activities in sequence. Set their notebook references
   to the matching notebooks in your workspace:

   | Activity | Notebook | Run after |
   |---|---|---|
   | `BuildOperationalGold` | `nb_espc26_silver_to_gold` | `TransformBronzeToSilver` succeeds |
   | `EnrichCustomerFeedback` | `nb_espc26_ai_enrichment` | `BuildOperationalGold` succeeds |
   | `PublishFeedbackGold` | `nb_espc26_feedback_to_gold` | `EnrichCustomerFeedback` succeeds |

4. Validate and save the pipeline. Run it only after confirming the incremental
   source configuration and file ledger. In **Output**, inspect each activity:
   a successful operational Gold step does not establish that AI or feedback
   Gold succeeded. Compare the feedback tables using Lab 4's verification.

Failure, retry, replay and late-arrival behavior remain unverified. Promote
changes to TST and PRD through CI/CD, not by running this DEV exercise directly
there.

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
   `20261127` in their filenames to their respective BO1 folders. Configure
   the exact filenames and paths for the source entries. Run the parent
   pipeline once; its Silver and Gold activities follow successful source
   processing. If the AI activities are configured, they follow operational
   Gold and publish feedback only after enrichment succeeds.
4. Confirm that the original orders remain, order `1001` and its item each
   appear once, and refund `2` is completed.
5. Run the new pipeline again without adding files. Confirm that no duplicate
   business records or Bronze versions are added.
6. For a separate late-arrival test, deliver the older refund file with
   `20261126` in its filename to `Files/BO1/refunds`. Configure its exact
   filename and path before running; the pipeline does not discover new
   filenames automatically. Verify that refund `2` remains completed.
7. Test a failed run and retry in an isolated workshop workspace. Confirm that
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
* Both refund changes remain traceable in Bronze; Silver retains the newer
  completed version after the older file arrives.
* Replaying a file or retrying after an interrupted write does not create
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
