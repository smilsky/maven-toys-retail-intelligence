USE maven_toys_analytics
;

# 1. Row counts

SELECT  'dim_product' AS table_name,
        COUNT(*) AS row_count
FROM dim_product
UNION ALL
SELECT  'dim_store', 
		COUNT(*) 
FROM dim_store
UNION ALL
SELECT  'dim_date', 
		COUNT(*) 
FROM dim_date
UNION ALL
SELECT  'fact_sales', 
		COUNT(*) 
FROM fact_sales
UNION ALL
SELECT  'fact_inventory', 
		COUNT(*) 
FROM fact_inventory
;

# 2. Financial reconciliation

SELECT  COUNT(*) AS sales_records,
    	SUM(s.units) AS units_sold,
	    SUM(s.units * p.product_price) AS revenue,
	    SUM(s.units * p.product_cost) AS cogs,
	    SUM(s.units * (p.product_price - p.product_cost)) AS gross_profit,
	    ROUND(100.0 * SUM(s.units * (p.product_price - p.product_cost)) / NULLIF(SUM(s.units * p.product_price), 0), 2) AS gross_margin_pct
FROM fact_sales s
JOIN dim_product p
ON s.product_id = p.product_id
;