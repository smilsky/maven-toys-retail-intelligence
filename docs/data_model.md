# Data Model & Solution Architecture

## 1. Solution Architecture

The solution follows a layered BI architecture, separating source data, data transformation, semantic modeling and report presentation.

```mermaid
flowchart TD
    A[Source CSV Files] --> B[MySQL Raw Database]
    B --> C[SQL Transformation and Validation]
    C --> D[MySQL Analytical Database]
    D --> E[Power Query]
    E --> F[Power BI Semantic Model]
    F --> G[DAX Analytical Layer]
    G --> H[Executive Overview]
    G --> I[Commercial Performance]
    G --> J[Inventory Intelligence]
```

### Architectural Layers

| Layer | Responsibility |
|---|---|
| Source | Original CSV datasets |
| Raw database | Preservation of source records |
| Transformation | Data typing, quality checks and integrity validation |
| Analytical database | Structured dimensional model |
| Semantic model | Relationships, metadata and filter propagation |
| Analytical layer | DAX measures and business logic |
| Presentation | Interactive dashboards and decision-support tools |

## 2. Dimensional Model

The analytical database follows a dimensional modeling approach based on two fact tables and three shared dimension tables.

This architecture is also known as a fact constellation, where multiple fact tables share conformed dimensions.

![Power BI Semantic Model](../screenshots/semantic_model.png)

### Fact Tables

| Table | Granularity | Records |
|---|---|---:|
| fact_sales | Individual sales record | 829,262 |
| fact_inventory | Store-product combination | 1,593 |

### Dimension Tables

| Table | Granularity | Records |
|---|---|---:|
| dim_product | Individual product | 35 |
| dim_store | Individual store | 50 |
| dim_date | Individual calendar day | 730 |

## 3. Entity Relationships

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_SALES : calendar_date
    DIM_PRODUCT ||--o{ FACT_SALES : product_id
    DIM_STORE ||--o{ FACT_SALES : store_id
    DIM_PRODUCT ||--o{ FACT_INVENTORY : product_id
    DIM_STORE ||--o{ FACT_INVENTORY : store_id
```

| Dimension | Fact table | Relationship key | Cardinality |
|---|---|---|---|
| dim_date | fact_sales | calendar_date → sale_date | 1:N |
| dim_product | fact_sales | product_id | 1:N |
| dim_store | fact_sales | store_id | 1:N |
| dim_product | fact_inventory | product_id | 1:N |
| dim_store | fact_inventory | store_id | 1:N |

All five core relationships are active and use single-direction filtering from dimensions to fact tables.

No direct relationship exists between the two fact tables.

## 4. Modeling Decisions

### Shared Dimensions

Product and store dimensions are shared between sales and inventory facts.

This enables consistent product-level, category-level, store-level and location-level analysis across both business domains without directly joining fact tables of different granularities.

### Independent Inventory Snapshot

The inventory fact table is intentionally not connected to the calendar dimension.

The source inventory dataset represents a single snapshot rather than a historical time series. Connecting inventory to the sales calendar would introduce misleading temporal filtering.

Inventory demand calculations instead use a fixed historical sales window preceding the assumed snapshot date.

### Calendar Dimension

The calendar dimension covers January 1, 2022, through December 31, 2023.

A dedicated calendar table supports:

- Year-over-year comparisons.
- Comparable-period calculations.
- Month-over-month comparisons.
- Year-to-date calculations.
- Rolling-period calculations.
- Chronological sorting.

Automatic date/time tables are disabled to maintain a centralized time intelligence architecture.

### Single-Direction Filtering

Single-direction relationships were selected to maintain predictable filter propagation, avoid ambiguous relationship paths and simplify analytical calculations.

## 5. Supporting Semantic Model Tables

In addition to the core dimensional model, several supporting tables were created within Power BI.

| Table | Purpose |
|---|---|
| _Measures | Centralized storage of DAX measures |
| Revenue Bridge | Revenue growth decomposition components |
| Inventory Health | Inventory status categories |
| Replenishment Target | Interactive replenishment scenario parameter |

These tables remain disconnected from the core fact and dimension tables. Their analytical behavior is implemented through DAX.

This approach enables dynamic classifications, scenario analysis and custom analytical visualizations without introducing unnecessary physical relationships.

## 6. DAX Measure Organization

Measures are centralized within a dedicated measures table and organized into functional display folders.

| Folder | Responsibility |
|---|---|
| 00 System | Supporting calculations and report functionality |
| 01 Sales | Revenue, sales volume and commercial activity |
| 02 Profitability | Costs, gross profit and margins |
| 03 Time Intelligence | Historical comparisons and period-based calculations |
| 04 Commercial Performance | Growth decomposition, contributions and productivity |
| 05 Inventory | Stock health, demand estimation and replenishment |

Centralized measure management improves maintainability, discoverability and consistency across report pages.

## 7. Filter Context Architecture

| Filter | Executive Overview | Commercial Performance | Inventory Intelligence |
|---|---|---|---|
| Reporting period | Yes | Yes | No |
| Product category | Yes | Yes | Yes |
| Store location | Yes | Yes | Yes |
| Replenishment target | No | No | Yes |

Product category and store location filters are synchronized across all three report pages.

The reporting period is synchronized exclusively between the two sales-oriented pages.

The replenishment target is an independent scenario parameter that affects recommended replenishment quantities without modifying actual inventory observations.

## 8. Data Connectivity

Power BI connects to the MySQL analytical database using Import mode.

Import mode was selected because the dataset size is manageable and the project benefits from in-memory analytical performance.

The database layer handles structural transformations and data validation, while Power BI handles semantic modeling, context-dependent calculations and visualization.

## 9. Design Principles

The architecture was developed according to the following principles:

- Separation of source, transformation and presentation layers.
- Consistent dimensional modeling.
- Explicit fact table granularity.
- Predictable filter propagation.
- Centralized and reusable business logic.
- Reproducible data preparation.
- Independent analytical validation.
- Transparent modeling assumptions.
- Maintainability and extensibility.