# Lab 4 — Build Gold Analytics in the Warehouse

## Objective
Build Gold directly from validated Lakehouse Silver. Do not create Lakehouse Gold tables.

## Steps
1. Confirm Lab 3 succeeded and Silver tables are visible in the Lakehouse SQL analytics endpoint.
2. Open `wh_espc26_retail` in the same workspace and select **New SQL query**.
3. For a new Warehouse, run [warehouse_materialise.sql](../sql/warehouse_materialise.sql). Skip CREATE SCHEMA if gold exists. If all ten tables already exist, use [warehouse_refresh.sql](../sql/warehouse_refresh.sql) instead, after checking target column types and order. Do not run both scripts. If only some tables exist, inspect and resolve the partial creation first.
4. Run [benchmark.sql](../sql/benchmark.sql) in the Warehouse.

## Expected results
Ten operational Gold tables: four dimensions, three facts, inventory_health, sales_variance and return_performance. The original snapshot gives September Electronics net revenue of £981,000 (2025) and £585,000 (2026), a 40.4% decline. Completed refunds of £1,000 are separate. After incremental loads, reconcile against current Silver instead of the original snapshot.

Compare Warehouse fact counts and revenue with Lakehouse Silver order items; reconcile return quantities, refund totals by status and inventory risk. Investigate discrepancies before continuing.

## Important
The old Silver-to-Gold and feedback-to-Gold notebooks write Lakehouse Gold. Do not run them. The old incremental pipeline export may still invoke them: follow Lab 2.1 to remove those activities before running. For optional feedback, confirm the latest Lab 3B run succeeded and the printed run ID matches the Silver status, then run [warehouse_feedback.sql](../sql/warehouse_feedback.sql) in Warehouse. Keep feedback excluded from the Data Agent until reviewed.

The new SQL has been statically translated from the original Spark logic, not executed in Fabric. Validate schema compatibility and benchmark results before relying on it.

Next: [Lab 4.1 — SQL sales investigation](Lab-04_1-SQL-Sales-Investigation.md).
