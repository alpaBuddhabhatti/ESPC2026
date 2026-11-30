---
title: Lab 02_1 - Incremental Retail Ingestion (Bronze Only)
description: Ingest new retail CSV files into Bronze without overwriting the initial load
author: Alpa Buddhabhatti
ms.date: 2026-12-01
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - incremental ingestion
  - retail
  - Bronze
estimated_reading_time: 30
---

# Lab 02_1 — Incremental Retail Ingestion (Bronze Only)

## Objective and boundary

This optional lab extends [Lab 2](Lab-02-Bronze-Ingestion.md). **Only ingest and validate incremental files in the Lakehouse Bronze tables.** Do not run Silver transformations, Gold notebooks, Warehouse SQL, Fabric Data Agents, or Foundry in this exercise.

```text
Initial Bronze tables (Lab 2)
       +
Three new BO1 CSV files
       |
       v
Incremental parent pipeline -> child pipeline -> Bronze append + ingestion audit
       |
       v
Validate Bronze counts, new rows and file history
```

The existing Lab 2 full-load pipeline is separate and must not be rerun against these tables after the increment, because eligible full-load copies can overwrite Bronze data.

## Prerequisites and files

1. Complete [Lab 2](Lab-02-Bronze-Ingestion.md) and verify that the initial Bronze tables and ingestion audit exist. Record the original counts: **120 orders, 120 order items, and 2 refunds**.
2. Use these existing [pipeline templates](../pipeline_templates/):
   - `pl_espc26_ingest_retail_Lab_2_1_chid.zip` — child (the filename is spelled `chid` in the repository).
   - `pl_espc26_ingest_retail_Lab_2_1.zip` — parent.
3. Use the three files dated `20261127` from [incremental/retail](../data/incremental/retail/). Upload only these three files initially:
   - `orders/2026/11/27/orders_20261127_090000.csv`
   - `order_items/2026/11/27/order_items_20261127_090000.csv`
   - `refunds/2026/11/27/refunds_20261127_150000.csv`

In your existing `lh_espc26_retail` Lakehouse, create these **Files** folders and upload each CSV to its corresponding folder (upload the CSV, not its local dated folder):

| Lakehouse Files folder | File to upload |
|---|---|
| `Files/BO1/orders` | `orders_20261127_090000.csv` |
| `Files/BO1/order_items` | `order_items_20261127_090000.csv` |
| `Files/BO1/refunds` | `refunds_20261127_150000.csv` |

The previous `Files/source/retail` input files are unchanged.

## Step 1 — Prepare incremental configuration

The reviewed DEV parent expects `config.ingestion_sources_incremental`; the original Bronze setup notebook does **not** create that table.

Attach an existing notebook to your Lakehouse. In a **fresh** lab environment, execute the following Spark SQL cell. If the incremental configuration already exists, inspect it instead of overwriting it:

```sql
%%sql
CREATE TABLE IF NOT EXISTS config.ingestion_sources_incremental
USING DELTA AS
SELECT *, concat(source_name, '_') AS file_prefix
FROM config.ingestion_sources
WHERE source_name IN ('orders', 'order_items', 'refunds');

UPDATE config.ingestion_sources_incremental
SET source_path = concat('Files/BO1/', source_name),
    load_type = 'incremental',
    is_active = true;

SELECT config_id, source_name, source_path, target_schema,
       target_table, load_type, file_prefix, is_active
FROM config.ingestion_sources_incremental;
```

Verify **exactly three active rows** for `orders`, `order_items` and `refunds`, pointing to the three BO1 folders and the existing Bronze targets. Do not edit `config.ingestion_sources` used by Lab 2.

**Important:** This configuration SQL is based on the DEV parent definition and has not been executed in a clean attendee workspace. If your metadata table has different column names or types, inspect the schema first; do not force the script to run. Allow the Lakehouse SQL analytics endpoint to synchronize before the pipeline's ReadConfig lookup.

## Step 2 — Import and bind the pipelines

1. Create a blank pipeline and import the **child** ZIP first. Then create a second blank pipeline and import the **parent** ZIP.
2. Rebind every workspace, Lakehouse and connection reference to **your own** resources using the Fabric UI. Do not retain or manually copy resource GUIDs from another workspace.
3. In the parent, check `ReadConfig`, `Get Metadata`, the file filter and `Invoke pipeline1`. Select **your imported child** in the Execute Pipeline activity; retain its `fileList` and `sourceConfig` parameter expressions, with wait-on-completion.
4. In the child, check `ReadConfig`, `CopyCsvToBronze`, and the audit-related Copy activities, including **both Source and Destination** settings. Confirm they target your own Bronze Lakehouse and audit tables.
5. The parent must perform **Bronze ingestion only**. If your imported version has any downstream `TransformBronzeToSilver`, `BuildOperationalGold`, `EnrichCustomerFeedback`, or `PublishFeedbackGold` activities, **remove or disable these activities and reconcile their dependency links** before running. Preserve source ingestion, the child calls and failure reporting.
6. Validate and save the parent and child. If activity bindings or expressions cannot be verified, **do not run the pipeline**.

The repository ZIP exports have **not** been compared against the latest DEV definitions or end-to-end tested in a fresh attendee workspace. Inspect the imported definitions rather than assuming they match the instructions.

## Step 3 — Run incremental Bronze ingestion

1. Confirm the three CSV files are in the BO1 folders and the incremental configuration has three active rows.
2. Run `pl_espc26_ingest_retail_Lab_2_1` **once**.
3. In **Output**, inspect the parent and each child invocation. Check the discovered filenames, copy outcome, row counts, and ingestion audit. Each of the three supplied files contains **one row**.
4. If a copy or audit step fails, inspect the target and audit before retrying. A successful copy can precede a failed audit write.

## Step 4 — Validate Bronze only

Run these read-only Spark SQL cells in a notebook attached to `lh_espc26_retail`:

```sql
%%sql
SELECT 'bronze.orders' AS table_name, COUNT(*) AS row_count FROM bronze.orders
UNION ALL SELECT 'bronze.order_items', COUNT(*) FROM bronze.order_items
UNION ALL SELECT 'bronze.refunds', COUNT(*) FROM bronze.refunds;
```

| Bronze table | Initial Lab 2 | After three BO1 files |
|---|---:|---:|
| `bronze.orders` | 120 | **121** |
| `bronze.order_items` | 120 | **121** |
| `bronze.refunds` | 2 | **3** |

Verify the new order and order item, and inspect the raw history for refund 2:

```sql
%%sql
SELECT * FROM bronze.orders WHERE order_id = 1001;
SELECT * FROM bronze.order_items WHERE order_item_id = 1001;
SELECT * FROM bronze.refunds WHERE refund_id = 2;
```

`bronze.refunds` should retain the **original pending refund** and the **new completed version** as separate source records. Bronze deliberately retains change history; **this lab does not merge them into one current-state record**.

Confirm the audit records against the actual parent and child run IDs:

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

A successful pipeline status alone does not establish that the expected rows were copied: reconcile exact filenames, run IDs and counts.

## Optional Bronze-only checks

**Replay:** Without uploading more files, rerun the incremental pipeline as an isolated test. The filename-based audit is intended to skip already successful filenames. Check **Bronze counts and audit output**, not just the pipeline status. Replay safety is not a verified production guarantee.

**Late-arriving file:** Upload `refunds_20261126_090000.csv` into `Files/BO1/refunds`, then run the incremental parent. If processed once, **Bronze refunds rises to 4** and retains the original, version 2 and later-arriving version 1 records. Bronze does **not** choose the winning version here; that belongs in a separate Silver exercise.

Do not infer deletes from missing incremental records. Keep input files immutable, run only one incremental instance at a time, and investigate incomplete copy/audit states before retrying.

## Completion checklist

- [ ] Three BO1 folders contain the expected initial files.
- [ ] Three active entries exist in `config.ingestion_sources_incremental`.
- [ ] Parent and child pipelines point to this workspace's Lakehouse and connections.
- [ ] No Silver, Gold, Warehouse or AI activities execute in the incremental pipeline.
- [ ] Bronze counts are **121 / 121 / 3** after the three initial increments.
- [ ] Original Bronze records and the new refund version are both present.
- [ ] Exact filenames and copied rows reconcile with ingestion audit.

**End of Lab 2.1.** If you want to produce a current-state view later, continue separately with [Lab 3 — Silver](Lab-03-Silver-Transformation.md). Gold is handled in [Lab 4](Lab-04-Gold-Analytics.md), **not in this lab**.
