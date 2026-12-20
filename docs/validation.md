# Analytical Validation & Quality Assurance

## 1. Validation approach

The project separates ingestion checks, source quality assessment, analytical model validation, measure reconciliation and report-level functional testing. SQL scripts provide the database-side validation implementation. The benchmark tables below were additionally recalculated directly from the source CSVs using an independent Python calculation during documentation preparation. The final local PBIP and SQL script contents were not re-executed during that additional check.

The Power BI figures observed during project development agree with the corresponding benchmark values at the displayed precision. Expected results that were not individually observed in the final report are identified separately.

## 2. Data coverage and integrity

| Check                                    | Expected result |
|------------------------------------------|----------------:|
| Sales records                            |         829,262 |
| Products                                 |              35 |
| Stores                                   |              50 |
| Cities                                   |              29 |
| Product categories                       |               5 |
| Inventory records                        |           1,593 |
| Source calendar rows                     |             638 |
| Analytical calendar rows                 |             730 |
| Historical sales store-product pairs     |           1,631 |
| Pairs shared by sales and inventory      |           1,590 |
| Historical sales pairs missing inventory |              41 |
| Inventory pairs without historical sales |               3 |

Sales data covers January 1, 2022 to September 30, 2023. The analytical date dimension is designed to extend through December 31, 2023. Source counts and coverage were independently recomputed; the analytical calendar count is the expected result of the full-year calendar construction.

Primary key uniqueness, required-field completeness, numeric validity, type conversion and referential integrity are addressed by the ingestion and analytical validation scripts. See [Data Quality Assessment](data_quality.md).

## 3. Sales and profitability reconciliation

Default unfiltered reporting period: January 2022–September 2023.

| Metric                        |       Benchmark |
|-------------------------------|----------------:|
| Sales records                 |         829,262 |
| Units sold                    |       1,090,565 |
| Total revenue                 | \$14,444,572.35 |
| Total COGS                    | \$10,430,543.35 |
| Gross profit                  |  \$4,014,029.00 |
| Gross margin                  |          27.79% |
| Active stores                 |              50 |
| Active products               |              35 |
| Revenue per active store      |    \$288,891.45 |
| Gross profit per active store |     \$80,280.58 |

Financial calculations were independently recomputed by joining sales to catalog prices and costs and aggregating units, revenue and cost. Gross profit reconciles to revenue minus COGS; gross margin reconciles to gross profit divided by revenue.

## 4. Comparable-period and commercial reconciliation

Comparison: January–September 2023 versus January–September 2022.

| Metric                     |       Benchmark |
|----------------------------|----------------:|
| Prior comparable revenue   |  \$5,320,115.85 |
| Current comparable revenue |  \$6,962,074.27 |
| Prior comparable units     |         384,415 |
| Current comparable units   |         541,073 |
| Incremental revenue        |  \$1,641,958.42 |
| Revenue YoY                |         +30.86% |
| Volume effect              | +\$2,168,070.21 |
| Product mix effect         |   -\$526,111.79 |

The waterfall reconciles to prior revenue plus volume and mix effects. The effects sum to incremental revenue. The category growth contributions reconcile to the overall growth rate, subject to display rounding.

| Category          | Contribution to overall revenue growth (percentage points) |
|-------------------|-----------------------------------------------------------:|
| Art & Crafts      |                                                     +24.20 |
| Toys              |                                                      +5.38 |
| Sports & Outdoors |                                                      +3.97 |
| Games             |                                                      +3.16 |
| Electronics       |                                                      -5.85 |
| Total             |                                                     +30.86 |

The YoY comparison excludes October–December 2022 because corresponding 2023 sales are unavailable. Full-period revenue remains a separate KPI.

## 5. Inventory reconciliation

Snapshot assumption: October 1, 2023. Demand window: September 1–30, 2023. Replenishment target: 30 days.

| Metric                                |    Benchmark |
|---------------------------------------|-------------:|
| Inventory combinations                |        1,593 |
| Stock on hand                         |       29,742 |
| Inventory value                       | \$300,209.58 |
| Active inventory combinations         |        1,227 |
| Stockout combinations                 |           77 |
| Stockout rate                         |        6.28% |
| Active-pair days of supply            |        13.93 |
| Total units sold in demand window     |       52,152 |
| Overall daily sales velocity          |     1,738.40 |
| Recommended replenishment units       |       32,789 |
| Excess inventory units                |        2,162 |
| Excess inventory value                |  \$21,857.38 |
| Estimated revenue at risk 7D          |  \$37,507.48 |
| Missing active inventory combinations |            5 |

The independent inventory calculation groups recent sales by store and product, left-joins demand to observed inventory records and evaluates shortages and excess at pair level. It excludes missing inventory records from stock-dependent metrics. The aggregate coverage denominator uses only the 52,122 recent units sold in observed active inventory pairs, rather than all 52,152 recent units.

### Inventory health distribution

| Status           | Observed pairs |
|------------------|---------------:|
| Stockout         |             77 |
| Low stock        |            287 |
| Healthy          |            727 |
| Excess stock     |            136 |
| No recent demand |            366 |
| Inactive         |              0 |
| Total            |          1,593 |

### Store-product spot checks

| Store              | Product        | Stock | Daily velocity | Replenishment (30 days) |    Risk 7D |
|--------------------|----------------|------:|---------------:|------------------------:|-----------:|
| Zacatecas 1        | Magic Sand     |     2 |           9.93 |                     296 | \$1,079.86 |
| Ciudad de Mexico 2 | Lego Bricks    |     2 |           3.53 |                     104 |   \$909.11 |
| Hermosillo 2       | Lego Bricks    |     9 |           4.10 |                     114 |   \$787.80 |
| Guanajuato 1       | Lego Bricks    |     7 |           3.60 |                     101 |   \$727.82 |
| Culiacan 1         | Animal Figures |     0 |           7.50 |                     225 |   \$681.98 |

Risk is rounded for presentation after the underlying calculation. Rounded daily velocity values are displayed only for readability; calculations use full precision.

## 6. Replenishment scenario tests

The following totals are independently calculated expected results for testing the parameter in the report. The 30-day baseline was reconciled during project development; the other two values are additional reference cases.

| Target days | Expected replenishment units |
|------------:|-----------------------------:|
|          14 |                       10,468 |
|          30 |                       32,789 |
|          60 |                       82,201 |

Recommended units must be nondecreasing as the target increases. Inventory value, stockout rate, days of supply, fixed excess threshold and seven-day risk should remain unchanged when only the replenishment target changes.

## 7. Functional acceptance tests

The following checklist records the intended acceptance criteria for manual Power BI Desktop testing. It is not an automated test log or an independently certified pass for each item.

- Sales reporting-period slicer is synchronized between the two sales pages, not the inventory page.
- Product category and store location slicers propagate across all three pages.
- Combined filters produce consistent KPI and chart results; clearing filters restores the baseline.
- Chart interactions are intentional; disconnected status or bridge tables do not create misleading cross-filtering.
- Inventory category charts filter the Inventory Action Center as configured.
- Replenishment parameter changes recommendations without changing observed stock or fixed risk metrics.
- Navigation buttons open the correct pages and highlight the active page.
- Methodology bookmarks open and close the panel without resetting slicers.
- Product profitability tooltip reflects the hovered product and the intended contribution denominator.
- Tooltip page is hidden from normal report navigation.
- Currency, quantity and percentage formatting are consistent; blank values are not misrepresented.
- Default report state uses the full sales reporting period, all categories and locations, and a 30-day replenishment target.

## 8. Supporting implementation

See the [SQL directory](../sql/) for ingestion, data quality, analytical transformation and BI measure validation scripts, and the [Power BI project](../powerbi/) for the executable semantic model and report definitions.

The numerical checks are deterministic for the supplied source files and stated assumptions. They do not validate the accuracy of the assumed snapshot date, the predictive accuracy of the demand proxy or the effectiveness of the replenishment policy in a real business.
