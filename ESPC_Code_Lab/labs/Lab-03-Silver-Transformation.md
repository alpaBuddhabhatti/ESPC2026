---
title: Lab 3 - Build Trusted Silver Data
description: Transform Bronze records into validated Silver tables with metadata
author: Alpa Buddhabhatti
ms.date: 2026-11-27
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - Notebook
  - data quality
  - Silver
estimated_reading_time: 40
---

## Objective

Use one metadata-driven notebook to convert the eleven Bronze tables from Lab 2
into typed, validated Silver tables. Review rejected records before continuing
to Gold.

## Before you begin

* Complete Lab 2 and confirm the eleven Bronze tables are available.
* Locate [nb_espc26_silver_metadata.ipynb](../notebooks/nb_espc26_silver_metadata.ipynb)
  in the workshop files.
* Use your schema-enabled `lh_espc26_retail` Lakehouse.

> [!WARNING]
> The version-aware notebook was run against the current DEV Bronze history.
> Do not rerun the Lab 2 full-load pipeline to reset Bronze tables; it can
> overwrite data and schema.

The core notebook creates Silver on the first run, then merges changed
snapshot rows by business key. It replaces quarantine tables on every run and
does not change Bronze. The initial snapshot load succeeded in a rehearsal
workspace; validate it in your own suitable snapshot environment. The separate
Lab 02_1 Bronze pipeline has passed a three-source DEV happy path. The updated
parent and Silver notebook activity also succeeded in DEV. A subsequent
read-only check confirmed the eleven Silver counts, with no null or duplicate
business keys and no quarantine rows. The optional incremental exercise remains
unverified.

## Import and attach the notebook

1. Open your ESPC workspace in Microsoft Fabric.
2. Select **Import** and choose the option to import a notebook. The button
   label can vary with the Fabric interface.
3. Select `nb_espc26_silver_metadata.ipynb` and complete the import.
4. Open the imported notebook. In the Lakehouse pane, add
   `lh_espc26_retail` and set it as the default Lakehouse.
5. Confirm the notebook is attached to the correct Lakehouse before running
   any cells. The notebook uses the Fabric Spark runtime.

If a cell reports `No default context found`, check that
`lh_espc26_retail` is attached and set as the default Lakehouse, then rerun the
failed cell.

## Inspect transformation metadata

1. Run the initial import and setup cells in order. The first setup creates
   these Delta configuration tables:
   * `config.transformation_tables`: source, target, key, merge mode, delete
     policy and processing order.
   * `config.transformation_columns`: source-to-target mapping, type, required
     flag, date or number format, and currency.
   * `config.transformation_rules`: enabled row, relationship and retail checks.
2. Review the displayed configuration tables. Existing configuration is reused,
   not replaced. If only some of the tables exist, the notebook stops so you
   can inspect the incomplete setup.
3. Run the configuration validation cell. Fix any reported mapping or schema
   problem before continuing.

The supplied mappings use eleven Bronze tables, their existing column names,
and their business keys. They identify the workshop price and refund fields as
GBP metadata. No currency conversion is performed.

## Run the transformation

1. Run the **Transform and quarantine** cell.
2. Review the summary for each table: Bronze, superseded, accepted and
   quarantined counts.
   Compare them with [Expected Results](../EXPECTED%20RESULTS.md). The supplied
   clean fixture is expected to have zero rejected rows.
3. Run the relationship and retail quality-gate cell.
4. Only when the gates pass, run the **Publish Silver** cell. It inserts new
   keys and updates changed values without replacing the whole Silver table.
5. Run the validation cell and inspect `silver.orders` and `quarantine.orders`.
   A duplicate-key query should return no rows.

### First-load results

On a clean initial run with the supplied fixture, check that the notebook:

1. Creates the three transformation configuration tables if they do not
   already exist and reports `Configuration valid: 11 active tables.`
2. Reports `All configured relationship and retail quality gates passed.`
3. Creates the eleven Silver tables and reports
   `Silver snapshot merge completed` with a run ID.
4. Shows the following published row counts. Compare these with the output
   for your own run.

| Silver table                   | First-load rows |
|--------------------------------|----------------:|
| `silver.orders`                |             120 |
| `silver.order_items`           |             120 |
| `silver.products`              |               4 |
| `silver.customers`             |              60 |
| `silver.stores`                |               3 |
| `silver.inventory`             |               6 |
| `silver.returns`               |               2 |
| `silver.return_items`          |               2 |
| `silver.refunds`               |               2 |
| `silver.inventory_adjustments` |               1 |
| `silver.campaigns`             |               1 |

These counts and the quality-gate message were observed in the rehearsal
workspace. The optional incremental exercise was skipped in that run. The
initial load does not validate incremental file processing or late arrivals.

The notebook reads the current Bronze snapshots in full to detect changes; it
does not yet use a watermark or change feed to reduce source reads. Rows absent
from Bronze are retained in Silver, not deleted. Unchanged rows retain their
existing lineage. All eleven Lab 2 sources currently use full Bronze loads.
For the verified initial load, each Bronze table is a current snapshot with at
most one row per business key. The updated notebook selects the highest
`_source_version` for versioned tables, treating null as the initial snapshot.
It stops on invalid or duplicate key/version pairs. In DEV, the quality gates
passed and Silver contained 121 orders, 121 order items and two refunds;
refund 2 was completed at version 2. Invalid versions, duplicate versions and
late arrivals have not been tested.
The published fixture counts apply to a clean first run; retained Silver rows
from earlier snapshots can change later counts.

The rules trim text, lowercase refund status, convert configured data types,
check required values and numeric ranges. For unversioned snapshots, the
notebook quarantines all records sharing a duplicate key. The quarantine row
includes the original record and a reason.
The relationship gates check configured foreign keys; retail gates check return
ownership, quantities and refund limits. The refund limit includes all refund
statuses, including pending. Inventory adjustment quantities can be negative.

> [!IMPORTANT]
> If a quality gate fails, do not continue to Gold. Previously published
> Silver tables can still exist and do not represent the failed run. A failure
> during publication can leave a mixture of old and new tables because
> publishing all eleven tables is not one transaction. Investigate before
> rerunning. Quarantine data contains original records, so restrict access.

## Expected Silver tables

`silver.orders`, `silver.order_items`, `silver.products`, `silver.customers`,
`silver.stores`, `silver.inventory`, `silver.returns`, `silver.return_items`,
`silver.refunds`, `silver.inventory_adjustments` and `silver.campaigns`.

## Optional incremental-load exercise

After the core lab succeeds, find the optional incremental cell at the bottom
of the notebook:

1. Change `RUN_OPTIONAL_INCREMENTAL_EXERCISE` from `False` to `True`.
2. Run only that cell. It creates `silver.orders_incremental_demo` from the
   current Silver orders, then inserts one order and updates another.
3. Check that the second merge replay has the same results and no duplicate
   keys. The notebook checks the inserted and updated values too.
4. The exercise never changes `silver.orders`. It refuses to overwrite an
   existing demo table. Inspect that table before deciding how to repeat it.

This is a small upsert demonstration, not a complete incremental pipeline.
Deletes, change ordering, watermarks, late arrivals and recovery need separate
design for each source.

## Source and design notes

The notebook reads configured Bronze tables rather than CSV files. A future API,
on-premises or SharePoint ingestion process can supply Bronze tables that match
the configured contract. Those connectors are not part of this lab.

Use explicit source-to-target mappings for names with spaces or symbols. The
notebook stops on missing, unmapped or conflicting columns rather than guessing.
Some source names may need mapping during ingestion if Bronze cannot accept
them. Date formats are configured per column; unsupported or invalid values
are rejected. `gbp` and `usd` number formats accept their matching symbols;
currency remains metadata, so this example does not handle mixed-currency
values in one column. Keyless sources require a separate key strategy.

Next: [Lab 4 — Gold analytics](Lab-04-Gold-Analytics.md), or first complete [optional Lab 3B — AI Functions](Lab-03B-AI-Functions.md) if available.

## Expected result and verification

**Expected result:** Eleven typed Silver tables are published after the
configured quality gates pass. A clean initial snapshot has the counts in
**First-load results** and no rejected fixture rows. After the supplied
increment, the expected current state is 121 orders, 121 order items, and
2 refunds, including refund 2 completed at version 2.

1. Open the output of the Silver notebook run in your DEV workspace. Confirm
   configuration validation, the relationship and retail quality-gate success
   message, and the `Silver snapshot merge completed` message. Check the
   per-table accepted and quarantined counts; investigate any unexpected
   rejection or failure before treating the run as passed.
2. In a notebook attached to `lh_espc26_retail`, run the validation cell
   described above and compare all eleven Silver counts with the first-load
   table for a clean snapshot. Confirm the duplicate-key check returns no
   rows. After incremental processing, use the phase-specific checks in
   [Lab 02_1](Lab-02_1-Incremental-Retail.md#expected-result-and-verification)
   instead of expecting initial counts for the changed tables.
3. Inspect the quarantine output and record the run ID, counts, quality-gate
   result, and discrepancies in the audit workbook. If publication fails,
   inspect the tables before retrying: publication is not a cross-table
   transaction. A successful notebook run does not prove replay or
   late-arrival behavior.
