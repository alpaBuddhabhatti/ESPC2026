SELECT YEAR(order_date) AS sales_year, SUM(net_revenue) AS net_revenue FROM gold.fact_sales WHERE MONTH(order_date)=9 AND category='Electronics' GROUP BY YEAR(order_date) ORDER BY sales_year;
SELECT * FROM gold.inventory_health WHERE below_reorder=1;
SELECT SUM(amount) AS completed_refunds FROM gold.fact_refunds WHERE status='completed';

SELECT YEAR(order_date) AS sales_year, store_id, product_id, SUM(net_revenue) AS revenue FROM gold.fact_sales GROUP BY YEAR(order_date),store_id,product_id ORDER BY sales_year,store_id;
SELECT SUM(amount) AS pending_refunds FROM gold.fact_refunds WHERE status='pending';
SELECT * FROM gold.sales_variance;
SELECT * FROM gold.return_performance;
