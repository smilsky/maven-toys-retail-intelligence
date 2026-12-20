USE maven_toys_analytics
;

# 1. Product dimension

CREATE TABLE dim_product 
	(
    product_id INT UNSIGNED PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    product_category VARCHAR(100) NOT NULL,
    product_cost DECIMAL(10, 2) NOT NULL,
    product_price DECIMAL(10, 2) NOT NULL
	)
;

# 2. Store dimension

CREATE TABLE dim_store 
	(
    store_id INT UNSIGNED PRIMARY KEY,
    store_name VARCHAR(255) NOT NULL,
    store_city VARCHAR(100) NOT NULL,
    store_location VARCHAR(100) NOT NULL,
    store_open_date DATE NOT NULL
	)
;

# 3. Date dimension

CREATE TABLE dim_date 
	(
    calendar_date DATE PRIMARY KEY,
    year SMALLINT NOT NULL,
    quarter TINYINT NOT NULL,
    month TINYINT NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    yearmonth VARCHAR(7) NOT NULL,
    yearmonth_sort INT NOT NULL,
    day_of_month TINYINT NOT NULL,
    day_of_week TINYINT NOT NULL,
    day_name VARCHAR(10) NOT NULL,
    is_weekend TINYINT NOT NULL
	)
;

# 4. Sales fact

CREATE TABLE fact_sales 
	(
    sale_id INT UNSIGNED PRIMARY KEY,
    sale_date DATE NOT NULL,
    store_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    units INT UNSIGNED NOT NULL,
    FOREIGN KEY (sale_date) REFERENCES dim_date(calendar_date),
    FOREIGN KEY (store_id) REFERENCES dim_store(store_id),
    FOREIGN KEY (product_id) REFERENCES dim_product(product_id)
	)
;

# 5. Inventory fact

CREATE TABLE fact_inventory 
	(
    store_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    stock_on_hand INT UNSIGNED NOT NULL,
    PRIMARY KEY (store_id, product_id),
    FOREIGN KEY (store_id) REFERENCES dim_store(store_id),
    FOREIGN KEY (product_id) REFERENCES dim_product(product_id)
	)
;
