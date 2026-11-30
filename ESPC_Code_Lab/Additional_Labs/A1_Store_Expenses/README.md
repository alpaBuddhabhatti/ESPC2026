# A1 — Add store expenses using metadata
Complete core Labs 2–4 first, before any incremental handoff. Use existing attached notebook with temporary %%sql cells, one statement per cell, for Spark SQL. Do not rerun setup. If already loaded, inspect rather than register again.
1. Upload [store_expenses.csv](store_expenses.csv) to Files/source/retail.
2. Run [01_register.sql](01_register.sql) in the Warehouse SQL editor. Stop on any conflict or partial registration.
3. Wait for endpoint sync. Run [02_eligibility.sql](02_eligibility.sql) in Lakehouse SQL analytics endpoint. Only expense ID 14 should be eligible. Do not run if any other active row appears.
4. Run existing pl_espc26_ingest_retail once. Verify copy and audit counts 6; run Bronze checks in [03_validate.sql](03_validate.sql).
5. Run existing nb_espc26_silver_metadata once. Run Silver checks in 03_validate.sql. Existing metadata is retained by the notebook.
6. Run [04_gold.sql](04_gold.sql) in Spark SQL. Expect 3 rows, 6 expenses, GBP 5000 (Manchester 1500, London 2250, Birmingham 1250).
7. Wait for endpoint sync. In wh_espc26_retail run [05_warehouse_create.sql](05_warehouse_create.sql) only if table absent. Verify total 5000.
8. Continue to A2 if desired. Do not deactivate Silver metadata. The existing operational Gold notebook does not create expense Gold; the separate SQL is necessary. No changes to original sales metrics.