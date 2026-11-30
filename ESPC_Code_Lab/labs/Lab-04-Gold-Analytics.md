---
title: Lab 4 - Build Gold Analytics
description: Create the sales, returns, refunds, and inventory analytics model
author: Alpa Buddhabhatti
ms.date: 2026-11-22
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - Gold
  - Warehouse
  - analytics
estimated_reading_time: 12
---

## Objective

Build business-ready data products for sales, inventory and returns/refunds; validate using SQL.

## Input

* Validated Silver tables

## Steps

1. Import [nb_espc26_silver_to_gold.ipynb](../notebooks/nb_espc26_silver_to_gold.ipynb)
   into your workspace and attach `lh_espc26_retail` as its default Lakehouse.
2. Run the notebook after the Silver checks succeed. It creates the Gold
   dimensions, sales, returns, refunds, inventory health, sales variance,
   and return performance tables. If the connected incremental pipeline has
   already run successfully, inspect its `BuildOperationalGold` activity
   instead of running the notebook again.
3. **Optional — only if Lab 3B succeeded:** Import [nb_espc26_feedback_to_gold.ipynb](../notebooks/nb_espc26_feedback_to_gold.ipynb)
   and attach the same default Lakehouse. After the current Lab 3B run
   succeeds, run this notebook to publish feedback with its review status.
   If the connected pipeline already succeeded, inspect
   `PublishFeedbackGold` instead.
4. Follow the Warehouse implementation and verification steps below.

If Lab 3B is blocked, the operational Gold cell can still run. The feedback
notebook reports the missing input as an error; any existing `gold.customer_feedback` may be
stale and must not be treated as a successful refresh.
Run the feedback notebook only after the current Lab 3B notebook reports success.
It checks the recorded enrichment status and run ID, but a failure before
the status write can leave an older status. Do not run these notebooks
concurrently.

## Gold model

**Architecture reference:** Gold dimensions and sales, return, refund, and inventory analytics (see workshop presentation).

## Core measures

| Measure | Definition |
|---|---|
| Gross sales | Quantity multiplied by unit price |
| Discount amount | Gross sales multiplied by discount rate |
| Net revenue | Gross sales less discount amount |
| Return value | Returned quantity multiplied by eligible unit value |
| Net sales | Net revenue less completed refunds |
| Refund rate | Refund value divided by net revenue |
| Return rate | Returned quantity divided by sold quantity |
| Revenue variance | Current-period net revenue less previous-period net revenue |
| Inventory risk | On-hand quantity compared with reorder point |

## SQL investigation

Answer these questions:

1. How much did net sales change from the previous period?
2. Which regions and stores contributed most to the decline?
3. Which categories and products declined the most?
4. Was the decline driven by order count, units, or order value?
5. Which products were below their reorder point?
6. Which products had the highest return rate?
7. What is the value of pending or overdue refunds?
8. Which stores need immediate attention?

## Validation

| Check | Expected result |
|---|---|
| Gold object inventory | All required dimensions and facts exist |
| Fact row count | Reconciles to validated Silver records |
| Revenue total | Matches the published expected value |
| Return and refund totals | Match their Silver sources |
| Inventory classifications | Match documented business rules |
| SQL benchmark | All benchmark answers pass |

## Result

Gold provides one consistent business definition for sales, returns, refunds, and inventory.

## Fallback

If Warehouse exposure is delayed, execute the SQL against the Lakehouse SQL endpoint and continue.


## SQL serving and metric checkpoint
Use the Lakehouse SQL analytics endpoint as the baseline. With Warehouse in the same workspace, verify cross-database access and use an explicit CTAS or INSERT SELECT to materialise approved Gold data; confirm names and permissions first. Compare net revenue (before refunds) separately from net sales (after completed refunds). Do not subtract the same refund twice.


## Implementation resources and boundaries
Import `../notebooks/nb_espc26_silver_to_gold.ipynb`, run `../sql/benchmark.sql` on the SQL analytics endpoint after sync. Expected net revenue: 2025 £981,000; 2026 £585,000; decline 40.36697% (40.4% rounded). Completed refund £1,000 is separate. This small fixture does not support robust causal inference. Warehouse materialisation is a core step; rehearse it before delivery.

## Warehouse implementation
1. Open `wh_espc26_retail` in the same workspace. Wait until the Gold
   Lakehouse tables appear in the SQL analytics endpoint.
2. In the Warehouse, select **New SQL query**. Open
   [warehouse_materialise.sql](../sql/warehouse_materialise.sql) and confirm
   the Lakehouse name. On the first run, execute `CREATE SCHEMA gold;`, then
   execute the remaining table-creation statements.
3. Inspect the results and confirm all ten tables exist. The script creates
   copies and is not a refresh script. If it fails partway, inspect the
   existing tables before continuing; do not blindly rerun it.
4. Run [benchmark.sql](../sql/benchmark.sql) in the Warehouse and compare its
   results with the Lakehouse endpoint. If blocked, use the endpoint fallback
   and record the missing Warehouse checkpoint.

For the optional feedback path, after a successful Gold refresh and endpoint
synchronization, materialize it separately on the first run:

```sql
CREATE TABLE gold.customer_feedback AS
SELECT * FROM [lh_espc26_retail].[gold].[customer_feedback];
```

The copy contains unreviewed AI outputs. Refresh the Warehouse copy
deliberately after later changes; a failed refresh can leave stale results.

## Expected result and verification

**Expected result:** Gold sales, returns, refunds, and inventory are available
for analytics and reconcile to Silver. The original snapshot gives September
Electronics net revenue of £981,000 in 2025 and £585,000 in 2026, a 40.4%
decline. Those benchmark values are not a guarantee for changed data.

1. Review the `nb_espc26_silver_to_gold` notebook output for a successful run.
   Open `lh_espc26_retail` and its SQL analytics endpoint; verify the Gold
   tables are present. If they are not yet visible, check notebook errors,
   permissions, and endpoint synchronization.
2. Open a new SQL query on the Lakehouse endpoint and run
   [benchmark.sql](../sql/benchmark.sql). For the clean original snapshot,
   compare the September Electronics totals with the expected values above.
   After increments, compare the results with the actual current Silver data
   and business rules rather than assuming the baseline still applies.
3. In the Lakehouse SQL analytics endpoint, run these read-only queries to
   compare current Silver and Gold totals:

   ```sql
   SELECT COUNT(*) AS rows_count,
          SUM(quantity * unit_price * (1 - discount_rate)) AS net_revenue
   FROM silver.order_items;
   SELECT COUNT(*) AS rows_count, SUM(net_revenue) AS net_revenue
   FROM gold.fact_sales;

   SELECT COUNT(*) AS rows_count, SUM(quantity) AS returned_quantity
   FROM silver.return_items;
   SELECT COUNT(*) AS rows_count, SUM(returned_quantity) AS returned_quantity
   FROM gold.fact_returns;

   SELECT status, COUNT(*) AS rows_count, SUM(amount) AS total_amount
   FROM silver.refunds GROUP BY status;
   SELECT status, COUNT(*) AS rows_count, SUM(amount) AS total_amount
   FROM gold.fact_refunds GROUP BY status;

   SELECT COUNT(*) AS rows_count,
          SUM(CASE WHEN on_hand < reorder_point THEN 1 ELSE 0 END) AS below_reorder
   FROM silver.inventory;
   SELECT COUNT(*) AS rows_count,
          SUM(CASE WHEN below_reorder = 1 THEN 1 ELSE 0 END) AS below_reorder
   FROM gold.inventory_health;
   ```

   Each Silver result should match its following Gold result. Investigate
   missing joins, changed data, or stale Gold if they differ. If Warehouse
   materialization was completed, run the benchmark in `wh_espc26_retail`
   and compare with the Lakehouse endpoint. Warehouse tables are copies and
   must be refreshed deliberately after changes; a new Gold run does not
   automatically refresh them.
4. Record the notebook outcome, SQL totals, reconciliation, and Warehouse
   status. If the Warehouse step is unavailable, record it as **blocked**;
   the endpoint fallback is not a successful Warehouse validation.
5. If Lab 3B succeeded, confirm the feedback notebook reports a refresh. Compare
   `gold.customer_feedback` with `silver.customer_feedback_enriched`: both
   should have eight unique feedback IDs for the supplied fixture, matching
   original text, AI fields and `pending` review status. Record this path as
   blocked if the input or refresh is unavailable. Do not treat generated
   sentiment or summaries as independently verified facts.


Next: [Lab 5 — Data Agent and Foundry](Lab-05-AI-Experience.md). The first-run CTAS script is not a refresh script; do not rerun it against existing tables. The incremental extension requires a separately validated Warehouse refresh.
