-- Run in wh_espc26_retail. First creation only. Lakehouse Silver must be synced.
-- If gold schema already exists, skip CREATE SCHEMA. If tables exist use warehouse_refresh.sql instead.
CREATE SCHEMA gold;
CREATE TABLE gold.dim_store AS
SELECT * FROM [lh_espc26_retail].silver.stores;

CREATE TABLE gold.dim_product AS
SELECT * FROM [lh_espc26_retail].silver.products;

CREATE TABLE gold.dim_customer AS
SELECT * FROM [lh_espc26_retail].silver.customers;

CREATE TABLE gold.fact_sales AS
SELECT i.product_id,i.order_id,i.order_item_id,i.quantity,i.unit_price,i.discount_rate,o.customer_id,o.store_id,o.order_date,p.category,p.unit_cost,i.quantity*i.unit_price AS gross_sales,i.quantity*i.unit_price*i.discount_rate AS discount_amount,i.quantity*i.unit_price*(1-i.discount_rate) AS net_revenue,i.quantity*i.unit_price*(1-i.discount_rate)-i.quantity*p.unit_cost AS profit FROM [lh_espc26_retail].silver.order_items i JOIN [lh_espc26_retail].silver.orders o ON i.order_id=o.order_id JOIN [lh_espc26_retail].silver.products p ON i.product_id=p.product_id;

CREATE TABLE gold.dim_date AS
SELECT DISTINCT order_date FROM gold.fact_sales;

CREATE TABLE gold.fact_returns AS
SELECT i.order_item_id,i.return_id,i.return_item_id,i.quantity AS returned_quantity,r.return_date,s.product_id,s.store_id,s.unit_price,s.discount_rate,i.quantity*s.unit_price*(1-s.discount_rate) AS return_value FROM [lh_espc26_retail].silver.return_items i JOIN [lh_espc26_retail].silver.returns r ON i.return_id=r.return_id JOIN gold.fact_sales s ON i.order_item_id=s.order_item_id;

CREATE TABLE gold.fact_refunds AS
SELECT * FROM [lh_espc26_retail].silver.refunds;

CREATE TABLE gold.inventory_health AS
SELECT *,CAST(CASE WHEN on_hand < reorder_point THEN 1 WHEN on_hand >= reorder_point THEN 0 ELSE NULL END AS bit) AS below_reorder FROM [lh_espc26_retail].silver.inventory;

CREATE TABLE gold.sales_variance AS
SELECT category,SUM(CASE WHEN YEAR(order_date)=2025 THEN net_revenue END) AS prior_revenue,SUM(CASE WHEN YEAR(order_date)=2026 THEN net_revenue END) AS current_revenue,SUM(CASE WHEN YEAR(order_date)=2026 THEN net_revenue END)-SUM(CASE WHEN YEAR(order_date)=2025 THEN net_revenue END) AS variance FROM gold.fact_sales WHERE MONTH(order_date)=9 GROUP BY category;

CREATE TABLE gold.return_performance AS
SELECT s.product_id,s.sold_quantity,COALESCE(r.returned_quantity,0) AS returned_quantity,CAST(COALESCE(r.returned_quantity,0) AS float)/NULLIF(s.sold_quantity,0) AS return_rate FROM (SELECT product_id,SUM(quantity) AS sold_quantity FROM gold.fact_sales GROUP BY product_id) s LEFT JOIN (SELECT product_id,SUM(returned_quantity) AS returned_quantity FROM gold.fact_returns GROUP BY product_id) r ON s.product_id=r.product_id;
