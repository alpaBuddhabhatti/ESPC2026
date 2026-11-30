---
Title: Lab 1 - Build the Fabric Foundation

Description: Create a Lakehouse, Warehouse, and source landing area in your new attendee workspace

Author: Alpa Buddhabhatti
ms.date: 2026-11-27
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - Lakehouse
  - Warehouse
Estimated_reading_time: 8
---

## Objective

Create new attendee-owned resources that will hold the complete ESPC Retail
Performance Intelligence solution. Use the workspace suffix you chose in
Lab 0. Do not reuse the instructor's Lakehouse, Warehouse, or source files.

## Input

* Successful Lab 0 validation
* Workshop source package

## Required files

Download the repository using **Code > Download ZIP** from [GitHub](https://github.com/alpaBuddhabhatti/ESPC2026), if you have not already done so. Extract it and open `ESPC_Code_Lab/data`. Keep the pipeline template ZIPs intact for Lab 2.

From the extracted `data` folder, select `orders.csv`, `order_items.csv`, `products.csv`, `customers.csv`, `stores.csv`, `inventory.csv`, `returns.csv`, `return_items.csv`, `refunds.csv`, `inventory_adjustments.csv`, `campaigns.csv`, and `ingestion_config.csv`. Do not upload feedback or incremental files yet.

## Steps

1. In Microsoft Fabric, open the new development workspace you created in
   Lab 0: `ESPC26_Retail_AI_DEV_<suffix>`.
2. Select **New item**, search for **Lakehouse**, and select it. Enter
   `lh_espc26_retail`. Keep **Lakehouse schemas** selected and select
   **Create**. A Lakehouse stores the workshop files and tables.
3. In the Lakehouse Explorer, point to **Files** and select its ellipsis
   (**...**). Select **New subfolder**, enter `source`, and create it.
   Expand **Files**, select the ellipsis beside `source`, and create a
   subfolder named `retail`.
4. Select the ellipsis beside `retail`, choose **Upload** > **Upload files**,
   and select the eleven operational CSV files and `ingestion_config.csv`
   from the local `data` folder. Confirm all 12 CSV files appear under `Files/source/retail`.
   The feedback fixture is in the separate [`data/lab_03b` folder](../data/lab_03b/) and should only be downloaded and uploaded for Lab 3B.
5. In Explorer, select the ellipsis beside **Tables**, select **New schema**,
   and create each of `bronze`, `silver`, `gold`, and `quarantine`.
   These schemas group the workshop tables.
6. Return to your workspace. Select **New item**, search for **Warehouse**,
   and create `wh_espc26_retail`.
7. Confirm that your Lakehouse and Warehouse are visible in the workspace.

If the files do not appear immediately, refresh the Lakehouse Explorer and
check the `retail` folder again. Do not upload the same files a second time
without first checking whether the upload completed.

## Understanding Fabric storage

After Lab 2 creates Bronze tables, open the Lakehouse, select **Tables > bronze > campaigns > File preview**. The table contains Parquet data files and a `_delta_log` folder. Together these form a Delta table: the transaction log identifies the active files and records table changes. Multiple Parquet files do not necessarily mean duplicate rows; old files may remain after an overwrite. Do not edit or delete these files manually.

Warehouse tables also store data in Delta Parquet format in OneLake, but Fabric manages their physical storage and transactions through the Warehouse SQL engine. Use T-SQL rather than manipulating underlying files.

The Lakehouse SQL analytics endpoint is automatically provisioned and exposes Lakehouse Delta tables for read-only T-SQL data queries. It supports SQL views and other supported SQL metadata objects, but not INSERT, UPDATE or DELETE against Lakehouse Delta tables. Use Spark or supported ingestion tools to change Lakehouse data. The Warehouse supports SQL data modification.

See [Workshop questions and answers](../../WORKSHOP_QA.md) for further discussion.

## Resource topology

**Architecture reference:** Fabric workspace, Lakehouse, Warehouse, and source files (see workshop presentation).

## Validation

1. Open the Lakehouse file explorer.
2. Confirm that every source file is present.
3. Open the local `data/ingestion_config.csv` in a spreadsheet or text editor.
4. Confirm that each active source has a target table and load order.
5. Confirm exactly 12 CSV files are present.

## Expected result

The workspace contains:

* One Lakehouse
* One Warehouse
* One source folder
* Eleven operational CSV files
* One metadata configuration file

## Fallback

If you cannot create a Warehouse, use the SQL endpoint of your own Lakehouse
for this lab and record the Warehouse checkpoint as blocked. Do not use the
instructor's Warehouse as your attendee resource.

Lab 3B provides separate instructions for uploading `customer_feedback.csv`.
Do not run the Bronze fallback notebook as a schema setup step: it also
overwrites Bronze tables.

## Lab exit checkpoint

Before continuing, confirm that:

* `ESPC26_Retail_AI_DEV_<suffix>` contains your new `lh_espc26_retail` and
  `wh_espc26_retail`.
* `Files/source/retail` contains all eleven operational CSV files and
  `ingestion_config.csv`.
* Every active source in `ingestion_config.csv` has a target table and load
  order.
* All 12 required CSV files are present.
* You verify the outcome before continuing (the optional workbook is not required).

## Expected result and verification

**Expected result:** Your DEV workspace contains the workshop Lakehouse and
Warehouse, and the eleven operational CSV files and configuration file are
available for ingestion.

1. Open `ESPC26_Retail_AI_DEV_<suffix>` and confirm `lh_espc26_retail` and
   `wh_espc26_retail` are listed. If the Warehouse is unavailable, record that
   checkpoint as **blocked** and use the stated Lakehouse endpoint fallback.
2. Open the Lakehouse, expand **Files** > **source** > **retail**, and compare
   the eleven operational filenames and `ingestion_config.csv` with
   the **Required files** list above. Under **Tables**, confirm the
   `bronze`, `silver`, `gold`, and `quarantine` schemas are present.
3. Open `ingestion_config.csv` from the workshop package and check that each
   active source has a target and load order. Record or inspect the observed results; the optional workbook is not required. Investigate missing files or configuration before
   continuing to ingestion.


Next: [Lab 2 — Bronze ingestion](Lab-02-Bronze-Ingestion.md).
