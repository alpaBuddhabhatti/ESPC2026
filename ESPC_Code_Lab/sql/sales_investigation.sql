-- Run in wh_espc26_retail. Read-only investigation.
-- 1. Revenue, change and percentage change
WITH totals AS (
 SELECT SUM(CASE WHEN YEAR(order_date)=2025 THEN net_revenue ELSE 0 END) AS prior_revenue,
 SUM(CASE WHEN YEAR(order_date)=2026 THEN net_revenue ELSE 0 END) AS current_revenue
 FROM gold.fact_sales WHERE category='Electronics' AND MONTH(order_date)=9 AND YEAR(order_date) IN (2025,2026)
)
SELECT *, current_revenue-prior_revenue AS change_gbp,
 100.0*(current_revenue-prior_revenue)/NULLIF(prior_revenue,0) AS change_pct FROM totals;
-- 2. Rank stores and products by decline
SELECT store_id, product_id,
 SUM(CASE WHEN YEAR(order_date)=2025 THEN net_revenue ELSE 0 END) AS prior_revenue,
 SUM(CASE WHEN YEAR(order_date)=2026 THEN net_revenue ELSE 0 END) AS current_revenue,
 SUM(CASE WHEN YEAR(order_date)=2026 THEN net_revenue ELSE -net_revenue END) AS change_gbp
FROM gold.fact_sales WHERE category='Electronics' AND MONTH(order_date)=9 AND YEAR(order_date) IN (2025,2026)
GROUP BY store_id,product_id ORDER BY change_gbp;
-- 3. Inventory and refunds: snapshot and status context, not causal proof
SELECT * FROM gold.inventory_health WHERE below_reorder=1;
SELECT status,SUM(amount) AS refund_amount FROM gold.fact_refunds GROUP BY status;
SELECT * FROM gold.return_performance;
-- 4. Campaign evidence from Silver (not a measure of effectiveness)
SELECT c.campaign_id,c.product_id,c.start_date,c.end_date
FROM [lh_espc26_retail].silver.campaigns c
JOIN gold.dim_product p ON c.product_id=p.product_id
WHERE p.category='Electronics' AND c.start_date <= '2026-09-30' AND c.end_date >= '2026-09-01';
