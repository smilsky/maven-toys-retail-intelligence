USE maven_toys_raw
;

# 1. Primary key uniqueness

SELECT  'sales' AS table_name,
        COUNT(*) - COUNT(DISTINCT sale_id) AS duplicate_keys
FROM sales
UNION ALL
SELECT  'products',
        COUNT(*) - COUNT(DISTINCT product_id)
FROM products
UNION ALL
SELECT  'stores',
        COUNT(*) - COUNT(DISTINCT store_id)
FROM stores
UNION ALL
SELECT  'inventory',
        COUNT(*) - COUNT(DISTINCT store_id, product_id)
FROM inventory
UNION ALL
SELECT  'calendar',
        COUNT(*) - COUNT(DISTINCT date)
FROM calendar
;

# 2. Data completeness

SELECT  'sales' AS table_name, 
		COUNT(*) AS invalid_rows
FROM sales
WHERE NULLIF(TRIM(sale_id), '') IS NULL
OR NULLIF(TRIM(date), '') IS NULL
OR NULLIF(TRIM(store_id), '') IS NULL
OR NULLIF(TRIM(product_id), '') IS NULL
OR NULLIF(TRIM(units), '') IS NULL
UNION ALL
SELECT  'products', 
		COUNT(*)
FROM products
WHERE NULLIF(TRIM(product_id), '') IS NULL
OR NULLIF(TRIM(product_name), '') IS NULL
OR NULLIF(TRIM(product_category), '') IS NULL
OR NULLIF(TRIM(product_cost), '') IS NULL
OR NULLIF(TRIM(product_price), '') IS NULL
UNION ALL
SELECT  'stores', 
		COUNT(*)
FROM stores
WHERE NULLIF(TRIM(store_id), '') IS NULL
OR NULLIF(TRIM(store_name), '') IS NULL
OR NULLIF(TRIM(store_city), '') IS NULL
OR NULLIF(TRIM(store_location), '') IS NULL
OR NULLIF(TRIM(store_open_date), '') IS NULL
UNION ALL
SELECT  'inventory', 
		COUNT(*)
FROM inventory
WHERE NULLIF(TRIM(store_id), '') IS NULL
OR NULLIF(TRIM(product_id), '') IS NULL
OR NULLIF(TRIM(stock_on_hand), '') IS NULL
UNION ALL
SELECT  'calendar', 
		COUNT(*)
FROM calendar
WHERE NULLIF(TRIM(date), '') IS NULL
;

# 3. Referential integrity

SELECT  'sales: missing products' AS quality_check,
        COUNT(*) AS invalid_rows
FROM sales s
LEFT JOIN products p
ON s.product_id = p.product_id
WHERE p.product_id IS NULL
UNION ALL
SELECT  'sales: missing stores', 
		COUNT(*)
FROM sales s
LEFT JOIN stores st
ON s.store_id = st.store_id
WHERE st.store_id IS NULL
UNION ALL
SELECT  'sales: missing dates', 
		COUNT(*)
FROM sales s
LEFT JOIN calendar c
ON CAST(s.date AS DATE) = STR_TO_DATE(c.date, '%m/%d/%Y')
WHERE c.date IS NULL
UNION ALL
SELECT  'inventory: missing products', 
		COUNT(*)
FROM inventory i
LEFT JOIN products p
ON i.product_id = p.product_id
WHERE p.product_id IS NULL
UNION ALL
SELECT  'inventory: missing stores', 
		COUNT(*)
FROM inventory i
LEFT JOIN stores st
ON i.store_id = st.store_id
WHERE st.store_id IS NULL
;

# 4. Business logic validation

SELECT  'Non-positive sales quantity' AS quality_check,
        COUNT(*) AS invalid_rows
FROM sales
WHERE CAST(units AS SIGNED) <= 0
UNION ALL
SELECT  'Negative inventory quantity', 
		COUNT(*)
FROM inventory
WHERE CAST(stock_on_hand AS SIGNED) < 0
UNION ALL
SELECT  'Negative product cost or price', 
		COUNT(*)
FROM products
WHERE CAST(REPLACE(product_cost, '$', '') AS DECIMAL(10,2)) < 0
OR CAST(REPLACE(product_price, '$', '') AS DECIMAL(10,2)) < 0
UNION ALL
SELECT  'Product price below cost', 
		COUNT(*)
FROM products
WHERE CAST(REPLACE(product_price, '$', '') AS DECIMAL(10,2)) < CAST(REPLACE(product_cost, '$', '') AS DECIMAL(10,2))
UNION ALL
SELECT  'Sales before store opening', 
		COUNT(*)
FROM sales s
JOIN stores st
ON s.store_id = st.store_id
WHERE CAST(s.date AS DATE) < CAST(st.store_open_date AS DATE)
;

# 5. Temporal coverage

SELECT  MIN(CAST(date AS DATE)) AS first_sales_date,
    	MAX(CAST(date AS DATE)) AS last_sales_date,
    	COUNT(DISTINCT date) AS distinct_sales_days,
    	DATEDIFF(MAX(CAST(date AS DATE)), MIN(CAST(date AS DATE))) + 1 AS period_days
FROM sales
;

# 6. Inventory coverage

## 6.1. Missing products in the inventory

WITH sales_combinations AS 
	(
    SELECT  DISTINCT store_id,
        	product_id
    FROM sales
	)
SELECT  COUNT(*) AS historical_combinations,
    	SUM(CASE WHEN i.product_id IS NOT NULL THEN 1 ELSE 0 END) AS matched_combinations,
    	SUM(CASE WHEN i.product_id IS NULL THEN 1 ELSE 0 END) AS missing_combinations
FROM sales_combinations s
LEFT JOIN inventory i
ON s.store_id = i.store_id
AND s.product_id = i.product_id
;

## 6.2. Inventory without sales

WITH sales_combinations AS 
	(
    SELECT  DISTINCT store_id,
        	product_id
    FROM sales
	)
SELECT  i.*
FROM inventory i
LEFT JOIN sales_combinations s
ON i.store_id = s.store_id
AND i.product_id = s.product_id
WHERE s.product_id IS NULL
;
