-- Existing ten Gold tables only. Check column types/order and Silver validation before running.
BEGIN TRY
BEGIN TRANSACTION;
DELETE FROM gold.dim_store;
INSERT INTO gold.dim_store
SELECT * FROM [lh_espc26_retail].silver.stores;

DELETE FROM gold.dim_product;
INSERT INTO gold.dim_product
SELECT * FROM [lh_espc26_retail].silver.products;

DELETE FROM gold.dim_customer;
INSERT INTO gold.dim_customer
SELECT * FROM [lh_espc26_retail].silver.customers;

DELETE FROM gold.fact_sales;
INSERT INTO gold.fact_sales (product_id,order_id,order_item_id,quantity,unit_price,discount_rate,customer_id,store_id,order_date,category,unit_cost,gross_sales,discount_amount,net_revenue,profit)
SELECT i.product_id,i.order_id,i.order_item_id,i.quantity,i.unit_price,i.discount_rate,o.customer_id,o.store_id,o.order_date,p.category,p.unit_cost,i.quantity*i.unit_price AS gross_sales,i.quantity*i.unit_price*i.discount_rate AS discount_amount,i.quantity*i.unit_price*(1-i.discount_rate) AS net_revenue,i.quantity*i.unit_price*(1-i.discount_rate)-i.quantity*p.unit_cost AS profit FROM [lh_espc26_retail].silver.order_items i JOIN [lh_espc26_retail].silver.orders o ON i.order_id=o.order_id JOIN [lh_espc26_retail].silver.products p ON i.product_id=p.product_id;

DELETE FROM gold.dim_date;
INSERT INTO gold.dim_date (order_date)
SELECT DISTINCT order_date FROM gold.fact_sales;

DELETE FROM gold.fact_returns;
INSERT INTO gold.fact_returns (order_item_id,return_id,return_item_id,returned_quantity,return_date,product_id,store_id,unit_price,discount_rate,return_value)
SELECT i.order_item_id,i.return_id,i.return_item_id,i.quantity AS returned_quantity,r.return_date,s.product_id,s.store_id,s.unit_price,s.discount_rate,i.quantity*s.unit_price*(1-s.discount_rate) AS return_value FROM [lh_espc26_retail].silver.return_items i JOIN [lh_espc26_retail].silver.returns r ON i.return_id=r.return_id JOIN gold.fact_sales s ON i.order_item_id=s.order_item_id;

DELETE FROM gold.fact_refunds;
INSERT INTO gold.fact_refunds
SELECT * FROM [lh_espc26_retail].silver.refunds;

DELETE FROM gold.inventory_health;
INSERT INTO gold.inventory_health
SELECT *,CAST(CASE WHEN on_hand < reorder_point THEN 1 WHEN on_hand >= reorder_point THEN 0 ELSE NULL END AS bit) AS below_reorder FROM [lh_espc26_retail].silver.inventory;

DELETE FROM gold.sales_variance;
INSERT INTO gold.sales_variance (category,prior_revenue,current_revenue,variance)
SELECT category,SUM(CASE WHEN YEAR(order_date)=2025 THEN net_revenue END) AS prior_revenue,SUM(CASE WHEN YEAR(order_date)=2026 THEN net_revenue END) AS current_revenue,SUM(CASE WHEN YEAR(order_date)=2026 THEN net_revenue END)-SUM(CASE WHEN YEAR(order_date)=2025 THEN net_revenue END) AS variance FROM gold.fact_sales WHERE MONTH(order_date)=9 GROUP BY category;

DELETE FROM gold.return_performance;
INSERT INTO gold.return_performance (product_id,sold_quantity,returned_quantity,return_rate)
SELECT s.product_id,s.sold_quantity,COALESCE(r.returned_quantity,0) AS returned_quantity,CAST(COALESCE(r.returned_quantity,0) AS float)/NULLIF(s.sold_quantity,0) AS return_rate FROM (SELECT product_id,SUM(quantity) AS sold_quantity FROM gold.fact_sales GROUP BY product_id) s LEFT JOIN (SELECT product_id,SUM(returned_quantity) AS returned_quantity FROM gold.fact_returns GROUP BY product_id) r ON s.product_id=r.product_id;

COMMIT TRANSACTION;
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
THROW;
END CATCH;
