USE maven_toys_raw;

CREATE TABLE sales 
	(
    sale_id VARCHAR(50),
    date VARCHAR(50),
    store_id VARCHAR(50),
    product_id VARCHAR(50),
    units VARCHAR(50)
	)
;

CREATE TABLE products 
	(
    product_id VARCHAR(50),
    product_name VARCHAR(255),
    product_category VARCHAR(255),
    product_cost VARCHAR(50),
    product_price VARCHAR(50)
	)
;

CREATE TABLE stores 
	(
    store_id VARCHAR(50),
    store_name VARCHAR(255),
    store_city VARCHAR(255),
    store_location VARCHAR(255),
    store_open_date VARCHAR(50)
	)
;

CREATE TABLE inventory 
	(
    store_id VARCHAR(50),
    product_id VARCHAR(50),
    stock_on_hand VARCHAR(50)
	)
;

CREATE TABLE calendar 
	(
    date VARCHAR(50)
	)
;