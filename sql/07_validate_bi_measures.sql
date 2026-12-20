
# 1. Sales & profitability validation

## 1.1. Full reporting period

SELECT  MIN(s.sale_date) AS first_sales_date,
    	MAX(s.sale_date) AS last_sales_date,
    	COUNT(*) AS total_sales_records,
    	SUM(s.units) AS total_units_sold,
    	SUM(s.units * p.product_price) AS total_revenue,
    	SUM(s.units * p.product_cost) AS total_cogs,
    	SUM(s.units * (p.product_price - p.product_cost)) AS gross_profit,
    	ROUND(100.0 * SUM(s.units * (p.product_price - p.product_cost)) / NULLIF(SUM(s.units * p.product_price), 0), 2) AS gross_margin_pct,
    	COUNT(DISTINCT s.store_id) AS active_stores,
    	COUNT(DISTINCT s.product_id) AS active_products
FROM fact_sales s
JOIN dim_product p
ON s.product_id = p.product_id
;

## 1.2. Filtered reporting period

SELECT  COUNT(*) AS total_sales_records,
    	SUM(s.units) AS total_units_sold,
    	SUM(s.units * p.product_price) AS total_revenue,
    	SUM(s.units * p.product_cost) AS total_cogs,
    	SUM(s.units * (p.product_price - p.product_cost)) AS gross_profit,
    	ROUND(100.0 * SUM(s.units * (p.product_price - p.product_cost)) / NULLIF(SUM(s.units * p.product_price), 0), 2) AS gross_margin_pct,
    	COUNT(DISTINCT s.store_id) AS active_stores,
    	COUNT(DISTINCT s.product_id) AS active_products
FROM fact_sales s
JOIN dim_product p
ON s.product_id = p.product_id
JOIN dim_store st
ON s.store_id = st.store_id
WHERE s.sale_date >= '2023-01-01'
AND s.sale_date < '2023-10-01'
AND p.product_category = 'Electronics'
AND st.store_location = 'Downtown'
;

# 2. Time intelligence validation

# 2.1. Full-period YoY comparison

WITH revenue_by_year AS 
	(
    SELECT  YEAR(s.sale_date) AS sales_year,
        	SUM(s.units * p.product_price) AS revenue,
        	SUM(s.units) AS units_sold
    FROM fact_sales s
    JOIN dim_product p
    ON s.product_id = p.product_id
    WHERE MONTH(s.sale_date) <= 9
    AND YEAR(s.sale_date) IN (2022, 2023)
    GROUP BY YEAR(s.sale_date)
	)
SELECT  c.revenue AS comparable_revenue,
    	py.revenue AS prior_year_revenue,
    	c.revenue - py.revenue AS revenue_yoy_change,
    	ROUND(100.0 * (c.revenue - py.revenue) / NULLIF(py.revenue, 0), 2) AS revenue_yoy_pct,
    	c.units_sold AS comparable_units,
    	py.units_sold AS prior_year_units,
    	ROUND(100.0 * (c.units_sold - py.units_sold) / NULLIF(py.units_sold, 0), 2) AS units_yoy_pct
FROM revenue_by_year c
JOIN revenue_by_year py
ON c.sales_year = py.sales_year + 1
WHERE c.sales_year = 2023
;

# 2.2. Monthly intelligence

WITH monthly AS 
	(
    SELECT  DATE_FORMAT(s.sale_date, '%Y-%m') AS sales_month,
        	YEAR(s.sale_date) AS sales_year,
        	SUM(s.units * p.product_price) AS revenue
    FROM fact_sales s
    JOIN dim_product p
    ON s.product_id = p.product_id
    GROUP BY 1, 2
	),
time_intelligence AS 
	(
    SELECT  * ,
        	LAG(revenue, 12) OVER (ORDER BY sales_month) AS revenue_prior_year,
        	LAG(revenue, 1) OVER (ORDER BY sales_month) AS revenue_prior_month,
        	SUM(revenue) OVER (PARTITION BY sales_year ORDER BY sales_month ROWS UNBOUNDED PRECEDING) AS revenue_ytd,
        	CASE
            	WHEN COUNT(*) OVER (ORDER BY sales_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) = 3
            		THEN AVG(revenue) OVER (ORDER BY sales_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
        	END AS revenue_rolling_3m_avg
    FROM monthly
	)
SELECT  * ,
    	ROUND(100.0 * (revenue - revenue_prior_year) / NULLIF(revenue_prior_year, 0), 2) AS revenue_yoy_pct,
    	ROUND(100.0 * (revenue - revenue_prior_month) / NULLIF(revenue_prior_month, 0), 2) AS revenue_mom_pct
FROM time_intelligence
ORDER BY sales_month
;

# 2.3. Partial-month selection

SELECT  SUM(CASE WHEN s.sale_date BETWEEN '2023-05-10' AND '2023-05-20' THEN s.units * p.product_price END) AS comparable_revenue,
    	SUM(CASE WHEN s.sale_date BETWEEN '2022-05-10' AND '2022-05-20' THEN s.units * p.product_price END) AS revenue_prior_year,
    	SUM(CASE WHEN s.sale_date BETWEEN '2023-01-01' AND '2023-05-20' THEN s.units * p.product_price END) AS revenue_ytd,
    	SUM(CASE WHEN s.sale_date BETWEEN '2023-02-01' AND '2023-04-30' THEN s.units * p.product_price END) / 3 AS revenue_rolling_3m_avg
FROM fact_sales s
JOIN dim_product p
ON s.product_id = p.product_id
;

# 3. Commercial performance validation

## 3.1. Revenue growth decomposition

WITH comparable AS 
	(
    SELECT  YEAR(s.sale_date) AS sales_year,
        	SUM(s.units) AS units_sold,
        	SUM(s.units * p.product_price) AS revenue
    FROM fact_sales s
    JOIN dim_product p USING (product_id)
    WHERE MONTH(s.sale_date) <= 9
    AND YEAR(s.sale_date) IN (2022, 2023)
    GROUP BY 1
	),
effects AS 
	(
    SELECT  py.revenue AS prior_year_revenue,
        	c.revenue AS current_revenue,
        	(c.units_sold - py.units_sold) * py.revenue / NULLIF(py.units_sold, 0) AS volume_effect
    FROM comparable c
    JOIN comparable py
    ON c.sales_year = py.sales_year + 1
	)
SELECT  prior_year_revenue,
    	volume_effect,
    	current_revenue - prior_year_revenue - volume_effect AS product_mix_effect,
    	current_revenue
FROM effects
;

## 3.2. Revenue growth contribution by category

WITH category_revenue AS 
	(
    SELECT  p.product_category,
        	SUM(CASE WHEN YEAR(s.sale_date) = 2022 THEN s.units * p.product_price ELSE 0 END) AS prior_revenue,
        	SUM(CASE WHEN YEAR(s.sale_date) = 2023 THEN s.units * p.product_price ELSE 0 END) AS current_revenue
    FROM fact_sales s
    JOIN dim_product p USING (product_id)
    WHERE MONTH(s.sale_date) <= 9
    AND YEAR(s.sale_date) IN (2022, 2023)
    GROUP BY 1
	)
SELECT  * ,
    	current_revenue - prior_revenue AS revenue_change,
    	ROUND(100.0 * (current_revenue - prior_revenue) / NULLIF(SUM(prior_revenue) OVER (), 0), 2) AS growth_contribution_pp
FROM category_revenue
ORDER BY growth_contribution_pp DESC
;

## 3.3. Store productivity

SELECT  st.store_location,
    	COUNT(DISTINCT s.store_id) AS active_stores,
    	SUM(s.units * p.product_price) AS revenue,
    	SUM(s.units * (p.product_price - p.product_cost)) AS gross_profit,
    	ROUND(SUM(s.units * p.product_price) / COUNT(DISTINCT s.store_id), 2) AS revenue_per_store,
    	ROUND(SUM(s.units * (p.product_price - p.product_cost)) / COUNT(DISTINCT s.store_id), 2) AS gross_profit_per_store
FROM fact_sales s
JOIN dim_product p USING (product_id)
JOIN dim_store st USING (store_id)
GROUP BY st.store_location WITH ROLLUP
;

## 3.4. Product profitability

WITH product_performance AS 
	(
    SELECT  p.product_name,
        	p.product_category,
        	SUM(s.units) AS units_sold,
        	SUM(s.units * p.product_price) AS revenue,
        	SUM(s.units * (p.product_price - p.product_cost)) AS gross_profit
    FROM fact_sales s
    JOIN dim_product p USING (product_id)
    GROUP BY 1, 2
	)
SELECT  * ,
    	ROUND(100.0 * gross_profit / NULLIF(revenue, 0), 2) AS gross_margin_pct,
    	ROUND(100.0 * revenue / NULLIF(SUM(revenue) OVER (), 0), 2) AS revenue_contribution_pct,
    	ROUND(100.0 * gross_profit / NULLIF(SUM(gross_profit) OVER (), 0), 2) AS profit_contribution_pct
FROM product_performance
ORDER BY revenue DESC
;

# 4. Inventory intelligence

## 4.1. Prepare an independent inventory validation dataset

DROP TEMPORARY TABLE IF EXISTS qa_inventory_pairs;

CREATE TEMPORARY TABLE qa_inventory_pairs AS
	(
	WITH recent_sales AS 
		(
	    SELECT  store_id,
	        	product_id,
	        	SUM(units) AS units_30d
	    FROM fact_sales
	    WHERE sale_date >= '2023-09-01' AND sale_date < '2023-10-01'
	    GROUP BY store_id, 
	    		 product_id
		)
	SELECT  i.store_id,
	    	i.product_id,
	    	st.store_name,
	    	st.store_location,
	    	p.product_name,
	    	p.product_category,
	    	p.product_cost,
	    	p.product_price,
	    	i.stock_on_hand,
	    	COALESCE(s.units_30d, 0) AS units_30d,
	    	COALESCE(s.units_30d, 0) / 30.0 AS daily_velocity
	FROM fact_inventory i
	JOIN dim_product p USING (product_id)
	JOIN dim_store st USING (store_id)
	LEFT JOIN recent_sales s
	ON i.store_id = s.store_id
	AND i.product_id = s.product_id
	)
;

## 4.2. Inventory KPIs

SELECT  COUNT(*) AS inventory_combinations,
    	SUM(stock_on_hand) AS stock_on_hand,
    	SUM(stock_on_hand * product_cost) AS inventory_value,
    	SUM(units_30d > 0) AS active_inventory_combinations,
    	SUM(units_30d > 0 AND stock_on_hand = 0) AS stockout_combinations,
    	ROUND(100.0 * SUM(units_30d > 0 AND stock_on_hand = 0) / NULLIF(SUM(units_30d > 0), 0), 2) AS stockout_rate_pct,
    	ROUND(30.0 * SUM(CASE WHEN units_30d > 0 THEN stock_on_hand ELSE 0 END) / NULLIF(SUM(units_30d), 0), 2) AS days_of_supply,
    	SUM(GREATEST(0, units_30d - stock_on_hand)) AS recommended_replenishment_units,
    	SUM(CASE WHEN units_30d > 0 THEN GREATEST(0, stock_on_hand - units_30d * 2) ELSE 0 END) AS excess_inventory_units,
    	SUM(CASE WHEN units_30d > 0 THEN GREATEST(0, stock_on_hand - units_30d * 2) * product_cost ELSE 0 END) AS excess_inventory_value,
    	ROUND(SUM(GREATEST(0, units_30d * 7 - stock_on_hand * 30) * product_price) / 30.0, 2) AS revenue_at_risk_7d
FROM qa_inventory_pairs
;

## 4.3. Inventory health distribution

WITH classified AS 
	(
    SELECT  * ,
        	CASE 
	        	WHEN units_30d > 0 AND stock_on_hand = 0 THEN 'Stockout'
            	WHEN units_30d > 0 AND stock_on_hand * 30 < units_30d * 7 THEN 'Low stock'
            	WHEN units_30d > 0 AND stock_on_hand * 30 > units_30d * 60 THEN 'Excess stock'
            	WHEN units_30d > 0 THEN 'Healthy'
            	WHEN stock_on_hand > 0 THEN 'No recent demand'
            	ELSE 'Inactive'
        	END AS inventory_status
    FROM qa_inventory_pairs
	)
SELECT  inventory_status,
    	COUNT(*) AS combinations,
    	ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS percentage
FROM classified
GROUP BY inventory_status
ORDER BY combinations DESC
;

## 4.4. Revenue risk and excess inventory by category

SELECT  product_category,
    	ROUND(SUM(GREATEST(0, units_30d * 7 - stock_on_hand * 30) * product_price) / 30.0, 2) AS revenue_at_risk_7d,
    	SUM(CASE WHEN units_30d > 0 THEN GREATEST(0, stock_on_hand - units_30d * 2) * product_cost ELSE 0 END) AS excess_inventory_value
FROM qa_inventory_pairs
GROUP BY product_category
ORDER BY revenue_at_risk_7d DESC
;

## 4.5. Replenishment parameter

WITH targets AS 
	(
    SELECT 14 AS target_days
    UNION ALL
    SELECT 30
    UNION ALL
    SELECT 60
	)
SELECT  t.target_days,
    	SUM(GREATEST(0, CEILING(i.units_30d * t.target_days / 30.0) - i.stock_on_hand)) AS recommended_replenishment_units
FROM qa_inventory_pairs i
CROSS JOIN targets t
GROUP BY t.target_days
ORDER BY t.target_days
;

## 4.6. Missing inventory combinations

WITH recent_sales AS 
	(
    SELECT  store_id,
        	product_id,
        	SUM(units) AS units_30d
    FROM fact_sales
    WHERE sale_date >= '2023-09-01' AND sale_date < '2023-10-01'
    GROUP BY store_id, product_id
    HAVING SUM(units) > 0
	)
SELECT  s.store_id,
    	s.product_id,
    	s.units_30d
FROM recent_sales s
LEFT JOIN fact_inventory i
ON s.store_id = i.store_id
AND s.product_id = i.product_id
WHERE i.store_id IS NULL
;

## 4.7. Inventory action center

SELECT  store_name,
    	product_name,
    	stock_on_hand,
    	ROUND(daily_velocity, 2) AS daily_sales_velocity,
    	ROUND(stock_on_hand * 30.0 / NULLIF(units_30d, 0), 2) AS days_of_supply,
    	GREATEST(0, units_30d - stock_on_hand) AS recommended_replenishment_units,
    	CASE WHEN units_30d > 0 THEN GREATEST(0, stock_on_hand - units_30d * 2) * product_cost ELSE 0 END AS excess_inventory_value,
    	ROUND(GREATEST(0, units_30d * 7 - stock_on_hand * 30) * product_price / 30.0, 2) AS revenue_at_risk_7d
FROM qa_inventory_pairs
ORDER BY revenue_at_risk_7d DESC
LIMIT 20
;