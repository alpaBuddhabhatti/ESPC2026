# A3 — Focused retail Data Agent
15–20 minutes. Complete Lab 4 Warehouse validation. Independent of expense labs. No new data or pipeline. Use a separate practice agent da_espc26_retail_practice to preserve the original.
1. Run [01_preflight.sql](01_preflight.sql) and [02_examples.sql](02_examples.sql) in wh_espc26_retail. Confirm schema and results. DEV Warehouse DDL confirms referenced columns.
2. Workspace > New item > Data agent. Add own Warehouse, select only gold.fact_sales, gold.dim_product, gold.sales_variance, gold.inventory_health.
3. Paste [agent instructions](03_agent.prompt) into Agent instructions; paste [source instructions](04_source.prompt) into source instructions if available.
4. Add example question/SQL pairs from comments and queries in 02_examples.sql where supported.
5. Ask [test questions](05_questions.prompt), compare against SQL and existing benchmark. Electronics 981000 vs 585000, decline 40.4%; inventory snapshot 2026-09-30 has product/store pairs 1/1 shortfall 30 and 2/2 shortfall 10. Do not infer causation. Refunds and expenses are outside scope.
6. Publish only if desired. Record blocked access separately. No live agent test performed.