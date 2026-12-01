# Lab 4.1 — Why are sales down? Investigate using SQL

## Objective
Act as the data engineer. Investigate the September Electronics sales decline before using AI.

## Steps
1. Complete [Lab 4](Lab-04-Gold-Analytics.md). Open the Warehouse `wh_espc26_retail` and select **New SQL query**.
2. Run the existing [benchmark.sql](../sql/benchmark.sql).
3. Run each section of [sales_investigation.sql](../sql/sales_investigation.sql) and record your findings.

| Question | Evidence to inspect |
|---|---|
| How much did revenue decline? | September 2025 vs 2026 revenue, GBP and percentage |
| Where did it decline? | Product and store contributions |
| Could stock availability be relevant? | Inventory below reorder point; a snapshot does not prove month-long shortages |
| Are returns or refunds relevant? | Return rates and refund status; refunds are separate from net revenue |
| Were promotions running? | Campaign dates and product IDs from Silver; no effectiveness or execution metrics |

## Expected baseline
- £981,000 versus £585,000, a £396,000 decline (40.4%).
- Two product-store inventory combinations below reorder point.
- One campaign for product 1, September 1–30, 2026. This establishes campaign scheduling only, not a promotion failure.
- Completed refunds £1,000 in the original snapshot.

If incremental data was loaded, use current results. Record possible explanations and missing evidence, not a proven root cause.

Next: [Lab 5 — ask the same questions using the Fabric Data Agent](Lab-05-AI-Experience.md).

The new read-only SQL has been checked against the repository table definitions but not executed in Fabric.
