-- Total sales (net revenue before refunds), September 2026?
SELECT SUM(net_revenue) AS sales_gbp FROM gold.fact_sales WHERE order_date >= '2026-09-01' AND order_date < '2026-10-01';
-- Sales by product ID?
SELECT product_id,SUM(net_revenue) AS sales_gbp FROM gold.fact_sales WHERE order_date >= '2026-09-01' AND order_date < '2026-10-01' GROUP BY product_id ORDER BY sales_gbp DESC;
-- Below reorder point on 30 September 2026?
SELECT product_id,store_id,on_hand,reorder_point,reorder_point-on_hand AS shortfall FROM gold.inventory_health WHERE snapshot_date='2026-09-30' AND on_hand<reorder_point ORDER BY shortfall DESC;
-- Category comparison?
SELECT category,prior_revenue,current_revenue,variance FROM gold.sales_variance;
-- Electronics comparison?
SELECT YEAR(order_date) AS sales_year,SUM(net_revenue) AS sales_gbp FROM gold.fact_sales WHERE category='Electronics' AND MONTH(order_date)=9 AND YEAR(order_date) IN (2025,2026) GROUP BY YEAR(order_date);
