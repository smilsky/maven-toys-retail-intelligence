USE maven_toys_analytics
;

# 1. Dimensions tables

# 1.1. Product dimension

INSERT INTO dim_product
	(
	SELECT  CAST(product_id AS UNSIGNED),
	    	TRIM(product_name),
	    	TRIM(product_category),
	    	CAST(REPLACE(product_cost, '$', '') AS DECIMAL(10, 2)),
	    	CAST(REPLACE(product_price, '$', '') AS DECIMAL(10, 2))
	FROM maven_toys_raw.products
	)
;

# 1.2. Store dimension

INSERT INTO dim_store
	(
	SELECT  CAST(store_id AS UNSIGNED),
	    	TRIM(store_name),
	    	TRIM(store_city),
	    	TRIM(store_location),
	    	CAST(store_open_date AS DATE)
	FROM maven_toys_raw.stores
	)
;

# 1.3. Date dimension

INSERT INTO dim_date
	(
	WITH RECURSIVE date_bounds AS 
		(
    	SELECT  MAKEDATE(
            	YEAR(MIN(STR_TO_DATE(`date`, '%m/%d/%Y'))), 1) AS start_date,
        		DATE(CONCAT(YEAR(MAX(STR_TO_DATE(`date`, '%m/%d/%Y'))), '-12-31')) AS end_date
    	FROM maven_toys_raw.calendar
		),
	date_series AS 
		(
    	SELECT  start_date AS dt
    	FROM date_bounds
    	UNION ALL
    	SELECT  DATE_ADD(dt, INTERVAL 1 DAY)
    	FROM date_series
    	CROSS JOIN date_bounds
    	WHERE dt < end_date
		)
	SELECT  dt AS calendar_date,
    		YEAR(dt) AS `year`,
    		QUARTER(dt) AS `quarter`,
    		MONTH(dt) AS `month`,
    		MONTHNAME(dt) AS month_name,
    		DATE_FORMAT(dt, '%Y-%m') AS yearmonth,
    		YEAR(dt) * 100 + MONTH(dt) AS yearmonth_sort,
    		DAY(dt) AS day_of_month,
    		WEEKDAY(dt) + 1 AS day_of_week,
    		DAYNAME(dt) AS day_name,
    		CASE WHEN WEEKDAY(dt) >= 5 THEN 1 ELSE 0 END AS is_weekend
	FROM date_series
	)
;

# 2. Populating fact tables

## 2.1. Sales

INSERT INTO fact_sales
	(
	SELECT  CAST(sale_id AS UNSIGNED),
    		CAST(`date` AS DATE),
    		CAST(store_id AS UNSIGNED),
    		CAST(product_id AS UNSIGNED),
    		CAST(units AS UNSIGNED)
	FROM maven_toys_raw.sales
	)
;

## 2.2. Inventory

INSERT INTO fact_inventory
	(
	SELECT  CAST(store_id AS UNSIGNED),
    		CAST(product_id AS UNSIGNED),
    		CAST(stock_on_hand AS UNSIGNED)
	FROM maven_toys_raw.inventory
	)
;