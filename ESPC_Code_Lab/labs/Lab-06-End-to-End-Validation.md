---
title: Lab 6 - Validate and Deploy the Complete Solution
description: Trace one business case through all layers and verify environment deployment
author: Alpa Buddhabhatti
ms.date: 2026-11-28
ms.topic: tutorial
keywords:
  - Microsoft Fabric
  - CI/CD
  - validation
  - Git
estimated_reading_time: 12
---

## Objective

Prove that the complete solution is traceable, reconciled, AI-grounded, and deployable to another environment.

## Input

* Completed core data Labs 1–4; Lab 5 results if available

The benchmark checks below use the original snapshot path. The workshop DEV
parent pipeline reported success through Silver, Gold, AI enrichment, and
feedback Gold. This does not establish that your results reconcile: validate
your own data and use snapshot benchmarks only when their inputs match.

## Part 1: Trace one business case

Trace the supplied order 2, order item 2, return 1 and refund 1 through the source and curated records.

1. Find the original record in `orders.csv`.
2. Find its related line in `order_items.csv`.
3. Locate the records in Bronze.
4. Locate the accepted records in Silver.
5. Find the product in `gold.dim_product`.
6. Find the sale in `gold.fact_sales`.
7. Find the return in `gold.fact_returns`.
8. Find the refund in `gold.fact_refunds`.
9. Run the Warehouse query for the same business key.
10. If available, ask the Data Agent to explain the case.
11. If available, ask Foundry for the recommended action.

## Trace map

**Architecture reference:** End-to-end trace from source to AI recommendation (see workshop presentation).

## Part 2: Run the acceptance checks

| Check | Pass condition |
|---|---|
| Source files | All required files present |
| Bronze | Row counts reconcile to the original manifest and any copied increments |
| Silver | No unexpected duplicate or relationship failures |
| Gold | Sales, returns, and refunds reconcile |
| Warehouse | Benchmark queries return expected results |
| Data Agent | Answers match Warehouse |
| Foundry | Summary cites evidence and limitations |
| Trace | One case is visible through every layer |

## Part 3: Version the solution

Follow sections 1-3 of the [Fabric portal Git and deployment guide](../CICD-Fabric-Portal-Steps.md).
Use your approved repository and branch, review the initial sync direction,
then commit and verify a controlled DEV change. Record the branch and commit
ID. The repository branch may be named `main`; use the one you connected.

## Part 4: Promote through CI/CD

Follow sections 4-7 of the [Fabric portal Git and deployment guide](../CICD-Fabric-Portal-Steps.md)
to assign approved workspaces, manually promote DEV definitions to TST,
review deployment history, and inspect Test bindings and connections.

Work in DEV by default. Perform Test data preparation, configuration, and
execution only when explicitly approved as part of your target validation
workflow. Do not deploy to or run items in PRD for this exercise. If the
target, permissions, or connections are not ready, record the affected
checks as blocked. Portal deployment is manual and is not automated CI/CD.
Section 8 of the guide lists the limits of the portal route. Section 9 gives
a Fabric CLI alternative for the Test preparation steps.

## Deployment flow

**Architecture reference:** Git and deployment flow from development to test (see workshop presentation).

## Completion test

The lab is complete when:

* One order can be traced from source to Gold and Warehouse; AI trace is checked separately if available
* Revenue and refund totals reconcile
* Available AI responses use the documented measures; unavailable AI is recorded separately
* Approved target deployment and validation each have their own evidence
* No unexplained failed validation remains

## Final result

You built, validated, explained, and versioned the DEV solution. Record target
deployment and validation separately when the approved workflow completes.

## Deployment boundary
Git tracks supported item definitions; deployment pipelines promote supported
items between assigned stages. Neither automatically copies Lakehouse table
data or all credentials. Handle target connections, data, and validation
through the approved workflow. Allow 25 minutes for deployment and 25 minutes
for acceptance; preparation and deployment times can vary.


## Implementation resources and boundaries
Record pass/fail/not run separately. A fallback is not a passed deployment. Use order 2, return 1, refund 1 for the trace.

## Expected result and verification

**Expected result:** The same business case is traceable through the completed
DEV layers, and current Gold and Warehouse results reconcile to their sources.
AI and target deployment are passed only when their own evidence is available.

1. In the supplied source CSV files, find order `2`, order item `2`, return
   `1`, and refund `1`. In a notebook attached to `lh_espc26_retail`, run each
   of these read-only cells:

   ```sql
   %%sql
   SELECT * FROM bronze.orders WHERE order_id = 2;
   ```

   ```sql
   %%sql
   SELECT * FROM silver.orders WHERE order_id = 2;
   ```

   ```sql
   %%sql
   SELECT order_id, order_item_id, product_id, net_revenue
   FROM gold.fact_sales WHERE order_id = 2 AND order_item_id = 2;
   ```

   ```sql
   %%sql
   SELECT return_id, order_item_id, product_id, return_value
   FROM gold.fact_returns WHERE return_id = 1 AND order_item_id = 2;
   ```

   ```sql
   %%sql
   SELECT refund_id, return_id, amount, status
   FROM gold.fact_refunds WHERE refund_id = 1 AND return_id = 1;
   ```

   Confirm the same keys connect the records and compare their values with the
   source and Silver tables. Inspect the related order item, return, and refund
   in Bronze and Silver if any value differs. Missing results or mismatches
   require investigation rather than a pass.
2. Run [benchmark.sql](../sql/benchmark.sql) in the Lakehouse SQL analytics
   endpoint and, if materialized and refreshed, in `wh_espc26_retail`.
   Reconcile sales and refunds with current Silver data. Use the original
   snapshot benchmarks only if no relevant changes have been applied. Allow
   for endpoint synchronization and investigate access or refresh problems.
3. If the agents were available and tested, compare their evidence and numbers
   with those SQL results. Record unavailable agent checks as **blocked** or
   **not run**; do not infer a complete source-to-AI trace from data checks
   alone.
4. Record DEV run IDs, trace results, SQL totals, and discrepancies in the
   audit workbook. For each target deployment and validation, record the
   approved deployment and its actual evidence, or mark it **blocked** or
   **not run**. Execute Test checks only when approved; do not run or modify
   PRD.
