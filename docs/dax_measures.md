# DAX Measures

## 1. Organization and source of truth

The Power BI semantic model centralizes measures in `_Measures`, organized into functional display folders. This document describes the business definitions, calculation patterns and context behavior of the principal measures. The version-controlled TMDL definitions in the Power BI project's `SemanticModel/definition/tables/` directory are the authoritative executable DAX source. The descriptions below are not a second implementation of that code.

| Folder                    | Responsibility                                                 |
|---------------------------|----------------------------------------------------------------|
| 00 System                 | Supporting measures, formatting and custom tooltip context     |
| 01 Sales                  | Sales activity, revenue and unit volume                        |
| 02 Profitability          | Cost, gross profit and margin                                  |
| 03 Time Intelligence      | Date boundaries, prior periods and growth                      |
| 04 Commercial Performance | Growth decomposition, contributions, ranking and productivity  |
| 05 Inventory              | Snapshot valuation, demand, stock health and scenario planning |

## 2. Sales and profitability

| Measure               | Business definition                                                |
|-----------------------|--------------------------------------------------------------------|
| Total Sales Records   | Number of sales fact rows; not the number of customer orders       |
| Total Units Sold      | Sum of units sold                                                  |
| Total Revenue         | Sum of units multiplied by the corresponding catalog selling price |
| Active Products       | Distinct products with sales in the current filter context         |
| Active Stores         | Distinct stores with sales in the current filter context           |
| Average Selling Price | Total revenue divided by total units sold                          |
| Total COGS            | Sum of units multiplied by the corresponding catalog unit cost     |
| Gross Profit          | Total revenue minus total COGS                                     |
| Gross Margin %        | Gross profit divided by total revenue                              |
| Gross Profit per Unit | Gross profit divided by total units sold                           |

Revenue and COGS are evaluated at sales-record granularity, using the product dimension to retrieve the corresponding price and cost. The gross margin at any aggregate level is the ratio of aggregate profit to aggregate revenue, not an arithmetic average of individual product margins. Division with an undefined denominator should return blank rather than a misleading zero or infinite value.

## 3. Time intelligence

| Measure or measure family          | Business definition                                                                  |
|------------------------------------|--------------------------------------------------------------------------------------|
| First Sales Date / Last Sales Date | Observed sales data boundaries                                                       |
| Revenue Comparable Period          | Revenue for the eligible current-period dates with a corresponding prior-year period |
| Revenue Prior Year                 | Revenue in the corresponding prior-year date context                                 |
| Revenue YoY %                      | Comparable-period revenue change divided by prior-year revenue                       |
| Incremental Revenue                | Comparable current revenue minus comparable prior-year revenue                       |
| Revenue Prior Month                | Revenue in the corresponding preceding month context                                 |
| Revenue YTD                        | Revenue accumulated from the beginning of the calendar year                          |
| Revenue Rolling 3M Avg             | Average monthly revenue over a rolling three-month window                            |
| Units Sold Comparable Period       | Units sold during the eligible current comparison period                             |

The date dimension spans complete calendar years, while observed sales end on September 30, 2023. The full-period KPI for total revenue covers January 2022 through September 2023, but the comparable YoY KPI compares January–September 2023 against January–September 2022. These are intentionally different analytical scopes. Dates outside observed data coverage must not be interpreted as confirmed zero-sales periods. Prior-period comparisons without an eligible baseline should not be presented as meaningful growth.

## 4. Commercial performance

### Productivity and contribution

| Measure or measure family                 | Business definition                                                                                |
|-------------------------------------------|----------------------------------------------------------------------------------------------------|
| Revenue per Store                         | Revenue divided by active stores                                                                   |
| Gross Profit per Store                    | Gross profit divided by active stores                                                              |
| Product Revenue Contribution %            | Product revenue divided by revenue for the relevant comparison population                          |
| Product Profit Contribution %             | Product gross profit divided by gross profit for the relevant comparison population                |
| Store Revenue Contribution %              | Store revenue divided by revenue for the relevant comparison population                            |
| Product Revenue Rank / Store Revenue Rank | Revenue ranking within the relevant product or store population                                    |
| Average Product Revenue                   | Average revenue per product for the intended comparison population                                 |
| Product Revenue Growth Contribution       | Category/product incremental revenue divided by the overall comparable prior-year revenue baseline |

Contribution measures and rankings require explicit control over the denominator or ranking population. The intended comparison population must be preserved while removing the individual entity filter as appropriate. For example, the product profitability tooltip shows Colorbuds contributing 20.80% of total gross profit in the unfiltered report state, not 100% of its own profit. Exact filter-removal functions and selection behavior are defined in the TMDL source.

### Revenue growth decomposition

Let `Q0`, `Q1` denote prior and current comparable units sold, `R0`, `R1` denote comparable revenue, and `ASP0 = R0 / Q0`, `ASP1 = R1 / Q1`.

``` text
Volume effect = (Q1 - Q0) × ASP0
Product mix effect = Q1 × (ASP1 - ASP0)
R1 = R0 + Volume effect + Product mix effect
```

The volume effect estimates the revenue change at the prior-period average selling price. The mix effect captures the remaining change in aggregate average selling price. Because catalog selling prices are fixed in the source dataset, this is a product-mix effect rather than an observed price-change effect. This is a mathematical attribution, not proof of causal drivers.

`ASP Comparable Period`, `ASP Prior Year`, `Revenue Volume Effect`, `Revenue Product Mix Effect` and `Revenue Bridge Value` support the waterfall. The disconnected Revenue Bridge table provides component labels. The final waterfall total represents current comparable revenue and must not be added as another incremental component.

## 5. Inventory measures

All demand-dependent inventory calculations use the fixed September 1–30, 2023 window preceding the assumed October 1, 2023 snapshot. Calculations involving shortages or excess are evaluated per observed store-product pair before aggregation.

| Measure or measure family             | Business definition                                                                                                        |
|---------------------------------------|----------------------------------------------------------------------------------------------------------------------------|
| Inventory Snapshot Date               | Assumed October 1, 2023 snapshot                                                                                           |
| Stock on Hand                         | Sum of observed stock quantities                                                                                           |
| Inventory Value                       | Stock on hand multiplied by catalog unit cost, summed over inventory pairs                                                 |
| Inventory Combinations                | Number of observed inventory store-product pairs                                                                           |
| Units Sold Last 30 Days               | Units sold in the fixed demand estimation window                                                                           |
| Daily Sales Velocity                  | Recent units sold divided by 30 calendar days                                                                              |
| Active Inventory Combinations         | Observed inventory pairs with positive recent sales velocity                                                               |
| Stockout Combinations                 | Active observed pairs with zero stock                                                                                      |
| Stockout Rate %                       | Stockout combinations divided by active inventory combinations                                                             |
| Days of Supply                        | Stock divided by daily velocity at pair level; active-stock total divided by active-pair velocity total at aggregate level |
| Target Days of Supply                 | Selected replenishment target; default 30 days                                                                             |
| Recommended Replenishment Units       | Positive shortfall from the rounded-up target stock, summed across observed pairs                                          |
| Excess Inventory Units                | Positive stock above 60 days of estimated demand, for positive-demand pairs                                                |
| Excess Inventory Value                | Excess units multiplied by catalog unit cost                                                                               |
| Revenue at Risk 7D                    | Estimated seven-day unmet demand multiplied by catalog selling price                                                       |
| Inventory Status                      | Pair-level stock health classification                                                                                     |
| Missing Active Inventory Combinations | Recent-sales pairs with no corresponding inventory observation                                                             |

For exact mathematical definitions, classification boundaries and assumptions, see [Inventory Methodology](inventory_methodology.md).

## 6. Filter context and DAX design

- Dimension filters propagate to the relevant fact tables through active single-direction relationships.
- Sales date filters affect sales measures. Inventory demand is anchored to the snapshot rather than the sales reporting-period slicer.
- Product and store filters apply to both business domains.
- The disconnected replenishment parameter changes the target stock requirement without modifying observed inventory or the fixed risk horizon.
- Iterator calculations preserve store-product granularity before aggregating replenishment, excess and revenue exposure. Netting shortages against surpluses across unrelated pairs would understate local stock risk.
- Inventory status is evaluated at pair level; the disconnected status table supports aggregate counts by classification.
- Formatting and tooltip measures are presentation helpers; the underlying numeric measures remain available for calculations and validation.

## 7. Validation and maintenance

The key measures were reconciled against independently calculated benchmarks. See [Validation](validation.md) for the numerical checks. When changing a measure, update the executable TMDL definition and review the corresponding business definition, dependent visuals and reconciliation tests.
