# Data Quality Assessment

## 1. Objective

Data quality assessment was performed before analytical modeling to identify structural inconsistencies, integrity issues and limitations that could affect business metrics.

The assessment was implemented using SQL and separated into ingestion validation, source data quality checks and analytical model validation.

## 2. Validation Framework

| Validation area | Purpose |
|---|---|
| Record counts | Verify completeness of data ingestion |
| Primary key uniqueness | Identify duplicate identifiers |
| Missing values | Identify incomplete records |
| Data type compatibility | Ensure reliable analytical transformations |
| Referential integrity | Validate relationships between facts and dimensions |
| Numeric validity | Identify invalid quantities, prices and costs |
| Date coverage | Establish available reporting periods |
| Inventory coverage | Identify missing store-product combinations |
| Financial reconciliation | Validate analytical calculations |

## 3. Dataset Coverage

| Entity | Record count |
|---|---:|
| Sales | 829,262 |
| Products | 35 |
| Stores | 50 |
| Inventory | 1,593 |
| Source calendar | 638 |
| Analytical calendar | 730 |

The analytical calendar was extended to cover complete calendar years.

## 4. Inventory Coverage Assessment

Inventory coverage was evaluated against historical sales at the store-product level.

| Coverage metric | Combinations |
|---|---:|
| Historical sales combinations | 1,631 |
| Inventory combinations | 1,593 |
| Combinations present in both datasets | 1,590 |
| Historical sales combinations missing inventory records | 41 |
| Inventory combinations without historical sales | 3 |
| Explicit zero-stock inventory combinations | 77 |
| Recent-demand combinations missing inventory records | 5 |

### Missing Inventory vs. Zero Stock

A missing inventory record does not necessarily indicate that a product is out of stock.

Consequently, missing inventory records are not automatically converted into zero-stock observations.

Confirmed stockouts are evaluated using explicit inventory records and recent demand.

This distinction prevents unsupported assumptions from inflating stockout rates, replenishment recommendations and estimated revenue exposure.

## 5. Identified Limitations and Modeling Decisions

| Limitation | Modeling decision |
|---|---|
| Inventory snapshot date is unspecified | Assume October 1, 2023 |
| No historical inventory observations | Restrict inventory analysis to snapshot-based metrics |
| No transaction-level prices | Use catalog-level product prices |
| No transaction-level costs | Use catalog-level product costs |
| No customer identifiers | Exclude customer-level analytics |
| No basket identifiers | Exclude basket-level and order-level analytics |
| Incomplete inventory coverage | Distinguish missing records from zero stock |
| No official inventory policies | Define and document analytical inventory thresholds |
| No confirmed lost-sales observations | Treat revenue at risk as estimated exposure |
| Incomplete final sales year | Use comparable periods for year-over-year analysis |

## 6. Data Preparation Strategy

The following principles were applied:

- Preserve original source data in a separate raw database.
- Convert source values into appropriate analytical data types.
- Enforce primary key and foreign key constraints.
- Maintain consistent fact table granularity.
- Extend the calendar dimension to support time intelligence.
- Avoid introducing unsupported inventory observations.
- Validate analytical outputs independently using SQL.

## 7. Supporting SQL Scripts

| Script | Purpose |
|---|---|
| `01_create_raw_tables.sql` | Raw database structure |
| `02_validate_ingestion.sql` | Ingestion validation |
| `03_data_quality_checks.sql` | Source data quality assessment |
| `04_create_analytical_tables.sql` | Analytical database structure |
| `05_populate_analytical_tables.sql` | Data transformation and population |
| `06_validate_analytical_tables.sql` | Analytical model validation |
| `07_validate_bi_measures.sql` | Independent BI measure reconciliation |

The SQL scripts provide a reproducible implementation of the data preparation and validation process.