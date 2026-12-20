# Data Dictionary

## 1. Data Architecture

The project uses two MySQL databases:

| Database | Purpose |
|---|---|
| `maven_toys_raw` | Raw source data preservation |
| `maven_toys_analytics` | Structured analytical data model |

The raw layer preserves source values, while the analytical layer applies appropriate data types, primary keys and foreign key constraints.

## 2. Analytical Tables

### dim_product

**Granularity:** One row per product.

**Records:** 35

| Column | Data type | Description |
|---|---|---|
| product_id | INT | Unique product identifier (PK) |
| product_name | VARCHAR | Product name |
| product_category | VARCHAR | Product category |
| product_cost | DECIMAL | Unit acquisition cost in USD |
| product_price | DECIMAL | Unit selling price in USD |

### dim_store

**Granularity:** One row per retail store.

**Records:** 50

| Column | Data type | Description |
|---|---|---|
| store_id | INT | Unique store identifier (PK) |
| store_name | VARCHAR | Store name |
| store_city | VARCHAR | City where the store operates |
| store_location | VARCHAR | Store location classification |
| store_open_date | DATE | Store opening date |

### dim_date

**Granularity:** One row per calendar day.

**Records:** 730

**Coverage:** January 1, 2022 – December 31, 2023.

| Column | Data type | Description |
|---|---|---|
| calendar_date | DATE | Unique calendar date (PK) |
| year | INT | Calendar year |
| quarter | INT | Calendar quarter |
| month | INT | Month number |
| month_name | VARCHAR | Month name |
| year_month | VARCHAR | Year-month identifier |
| year_month_sort | INT | Chronological year-month sorting key |
| day_of_month | INT | Day within the month |
| day_of_week | INT | Day of the week, starting with Monday |
| day_name | VARCHAR | Day name |
| is_weekend | BOOLEAN | Weekend indicator |

The calendar dimension covers complete calendar years to support consistent time intelligence calculations.

### fact_sales

**Granularity:** One row per source sales record.

**Records:** 829,262

| Column | Data type | Description |
|---|---|---|
| sale_id | INT | Unique sales record identifier (PK) |
| sale_date | DATE | Date of sale (FK) |
| store_id | INT | Store identifier (FK) |
| product_id | INT | Product identifier (FK) |
| units | INT | Quantity sold |

Revenue, cost of goods sold and gross profit are calculated using product-level prices and costs from `dim_product`.

### fact_inventory

**Granularity:** One row per store-product combination.

**Records:** 1,593

| Column | Data type | Description |
|---|---|---|
| store_id | INT | Store identifier (PK, FK) |
| product_id | INT | Product identifier (PK, FK) |
| stock_on_hand | INT | Available inventory quantity |

The table uses a composite primary key consisting of `store_id` and `product_id`.

The inventory table represents a single snapshot and does not contain historical inventory observations.

## 3. Measurement Conventions

| Attribute | Convention |
|---|---|
| Currency | USD |
| Sales volume | Individual product units |
| Sales granularity | Sales record |
| Inventory granularity | Store × Product |
| Sales coverage | Jan 2022 – Sep 2023 |
| Assumed inventory snapshot | October 1, 2023 |
| Demand estimation | Units sold during the preceding 30 days |

A sales record should not be interpreted as a complete customer order because the source dataset does not provide basket-level or customer-level identifiers.