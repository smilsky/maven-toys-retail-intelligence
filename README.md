# Maven Toys — Retail Performance & Inventory Intelligence

An end-to-end business intelligence solution for analyzing retail sales performance, profitability, commercial growth drivers and inventory optimization across a fictional Mexican toy retail chain.

[![Download Power BI Report](https://img.shields.io/badge/Download-Power%20BI%20Report-F2C811?logo=powerbi&logoColor=black)](https://github.com/smilsky/maven-toys-retail-intelligence/releases/latest)

## Project Overview

The project transforms raw transactional and inventory data into an interactive analytical solution, covering the entire BI development lifecycle — from data ingestion and validation to dimensional modeling, analytical measure development and dashboard design.

### Business Objectives

- Monitor revenue, profitability and sales performance.
- Identify key drivers of revenue growth.
- Evaluate product profitability and store productivity.
- Identify stockouts, low-stock conditions and excess inventory.
- Estimate potential revenue exposure caused by insufficient inventory.
- Support replenishment planning through interactive scenario analysis.

## Technology Stack

| Technology | Purpose |
|---|---|
| MySQL | Data storage, transformation and analytical modeling |
| SQL | Data preparation, quality assessment and independent validation |
| Power BI | Semantic modeling and interactive reporting |
| DAX | Analytical measures and business logic |
| Power Query | Data connectivity and preparation |
| JSON | Custom report theme and design system |
| Git & GitHub | Version control and project documentation |

## Dataset

Source: [Maven Analytics — Data Playground](https://mavenanalytics.io/data-playground), Mexico Toy Sales dataset.

| Attribute | Coverage |
|---|---:|
| Sales records | 829,262 |
| Units sold | 1,090,565 |
| Stores | 50 |
| Cities | 29 |
| Products | 35 |
| Product categories | 5 |
| Inventory records | 1,593 |
| Reporting period | Jan 2022 – Sep 2023 |

## Solution Architecture

**Source CSV files → MySQL raw layer → SQL transformations and validation → Analytical star schema → Power BI semantic model → DAX measures → Interactive reports**

The solution separates raw source data from the analytical database, ensuring reproducibility, data integrity and a clear separation between data preparation and reporting logic.

The analytical model consists of two fact tables and three shared dimension tables.

![Semantic Model](screenshots/semantic_model.PNG)

## Dashboard Overview

### 1. Executive Overview

A high-level view of financial and operational performance, designed for executive decision-making.

- Revenue, gross profit, gross margin and sales volume.
- Comparable-period year-over-year revenue growth.
- Monthly revenue and profitability trends.
- Revenue distribution across product categories and store locations.
- Top-performing stores.

![Executive Overview](screenshots/executive_overview.png)

### 2. Commercial Performance

An analytical view of the underlying drivers of commercial performance.

- Revenue growth decomposition into volume and product mix effects.
- Category contribution to overall revenue growth.
- Store productivity by location.
- Product-level profitability analysis.
- Custom interactive product profitability tooltips.

![Commercial Performance](screenshots/commercial_performance.png)

### 3. Inventory Intelligence

An operational decision-support dashboard focused on inventory health, revenue exposure and replenishment planning.

- Inventory valuation and stockout monitoring.
- Demand estimation and days of supply.
- Inventory health classification.
- Estimated seven-day revenue exposure.
- Excess inventory valuation.
- Dynamic replenishment recommendations using an adjustable target.
- Store-product-level Inventory Action Center.

![Inventory Intelligence](screenshots/inventory_intelligence.png)

## Key Analytical Findings

| Metric | Result |
|---|---:|
| Total revenue | $14.44M |
| Gross profit | $4.01M |
| Gross margin | 27.79% |
| Comparable-period revenue growth | +30.86% |
| Incremental comparable-period revenue | $1.64M |
| Inventory value | $300.21K |
| Active inventory stockout rate | 6.28% |
| Estimated seven-day revenue at risk | $37.51K |
| Excess inventory value | $21.86K |
| Recommended replenishment at 30-day target | 32,789 units |

Revenue growth was primarily driven by increased sales volume, partially offset by an unfavorable product mix effect.

Electronics generated the highest gross margin among product categories, while Toys generated the highest total revenue.

The inventory analysis identified simultaneous stock shortages and excess inventory, highlighting opportunities for more targeted replenishment planning.

## Technical Highlights

- Separate raw and analytical database layers.
- Structured SQL data quality and integrity checks.
- Dimensional modeling using a star schema.
- Reusable DAX measures organized into functional display folders.
- Comparable-period time intelligence.
- Revenue variance decomposition.
- Context-aware analytical calculations.
- Dynamic inventory replenishment parameter.
- Synchronized slicers and configured visual interactions.
- Custom report tooltips and bookmark-based methodology panel.
- Independent SQL reconciliation of key Power BI measures.

## Inventory Methodology and Limitations

The source dataset contains a single inventory snapshot without an explicit snapshot date. October 1, 2023, is therefore used as an analytical assumption.

Demand is estimated using sales observed during the preceding 30 days. Inventory thresholds and replenishment targets represent modeling assumptions rather than official company policies.

Revenue at risk represents estimated potential revenue exposure, not confirmed lost sales.

Missing inventory records are distinguished from confirmed zero-stock records. Historical inventory trends cannot be evaluated from the available dataset.

Revenue and profitability calculations use catalog-level product prices and costs.

## Repository Structure

```text
maven-toys-retail-intelligence/
├── sql/           # SQL development and validation scripts
├── powerbi/       # Power BI project and custom theme
├── docs/          # Technical and analytical documentation
├── screenshots/   # Dashboard and semantic model previews
├── .gitignore
└── README.md
```

## Technical Documentation

- [Data Dictionary](docs/data_dictionary.md)
- [Data Quality Assessment](docs/data_quality.md)
- [Data Model & Solution Architecture](docs/data_model.md)
- [DAX Measures](docs/dax_measures.md)
- [Inventory Methodology](docs/inventory_methodology.md)
- [Analytical Validation & QA](docs/validation.md)
- [Business Insights & Recommendations](docs/business_insights.md)

## Reproducing the Project

1. Obtain the Mexico Toy Sales dataset from Maven Analytics.
2. Create the raw database tables using the SQL scripts.
3. Import the source CSV files into the raw tables.
4. Execute the remaining transformation and validation scripts in sequence.
5. Open the Power BI project.
6. Configure the MySQL connection and refresh the semantic model.

## About the Project

This project was independently developed as a professional analytics portfolio case study, demonstrating end-to-end BI development, analytical problem-solving and business-oriented reporting.

The dataset represents a fictional business. Analytical findings are intended for demonstration purposes.