# Business Insights & Recommendations

## Executive summary

The Maven Toys dataset reveals a growing retail business with \$14.44M in catalog-based revenue and \$4.01M in gross profit over the observed 21-month sales period. Comparable revenue grew 30.86% in January–September 2023, driven by higher unit volume and partly offset by a less favorable product mix. Inventory analysis identifies simultaneous near-term shortage exposure and excess stock, suggesting opportunities to improve allocation and replenishment at individual store-product level.

All findings relate to a fictional retail dataset. Inventory results depend on the assumed October 1, 2023 snapshot and recent-sales demand proxy. Recommendations are proposed business actions, not measured outcomes.

## 1. Executive Overview — financial performance

![Executive Overview](../screenshots/executive_overview.png)

| Metric       | Jan 2022–Sep 2023 |
|--------------|------------------:|
| Revenue      |   \$14,444,572.35 |
| Gross profit |    \$4,014,029.00 |
| Gross margin |            27.79% |
| Units sold   |         1,090,565 |

### Revenue scale and profitability differ across categories

| Category          |     Revenue | Gross profit | Gross margin |
|-------------------|------------:|-------------:|-------------:|
| Toys              | \$5,093,241 |  \$1,079,527 |       21.20% |
| Art & Crafts      | \$2,705,364 |    \$753,354 |       27.85% |
| Electronics       | \$2,246,771 |  \$1,001,437 |       44.57% |
| Games             | \$2,226,836 |    \$673,993 |       30.27% |
| Sports & Outdoors | \$2,172,360 |    \$505,718 |       23.28% |

Toys generate the largest revenue and gross profit in absolute terms, but have the lowest category gross margin. Electronics generate nearly as much gross profit as Toys despite less than half their revenue, because their gross margin is substantially higher.

**Recommendation:** Evaluate product assortment and merchandising using both absolute profit and margin, rather than ranking categories by revenue alone. Protect high-margin products where demand supports them, while maintaining availability of high-volume core products.

### Store location productivity

| Location    | Stores | Total revenue | Revenue per store |
|-------------|-------:|--------------:|------------------:|
| Airport     |      3 |       \$1.29M |          \$429.9K |
| Downtown    |     29 |       \$8.22M |          \$283.4K |
| Residential |      6 |       \$1.66M |          \$276.0K |
| Commercial  |     12 |       \$3.28M |          \$273.3K |

Downtown stores account for 56.9% of total revenue, largely reflecting the size of their store network. Airport stores have the highest revenue per store, despite representing only three locations.

**Recommendation:** Investigate the drivers of airport store productivity and whether they can be replicated elsewhere. Revenue per store alone does not justify expansion: rent, staffing, store size, footfall and operating profit are not provided, and the airport sample is small.

## 2. Commercial Performance — growth drivers

![Commercial Performance](../screenshots/commercial_performance.png)

### Growth is volume-driven

| Metric     | Jan–Sep 2022 | Jan–Sep 2023 |
|------------|-------------:|-------------:|
| Revenue    |      \$5.32M |      \$6.96M |
| Units sold |      384,415 |      541,073 |

Revenue grew 30.86%, while units sold grew 40.75%. The difference is consistent with a decline in aggregate average selling price caused by the mix of products sold.

| Growth component        | Revenue impact |
|-------------------------|---------------:|
| Volume effect           |       +\$2.17M |
| Product mix effect      |       -\$0.53M |
| Net incremental revenue |       +\$1.64M |

Because source catalog prices are static, the negative mix effect should not be interpreted as evidence of discounting or price reductions. All stores opened before the reporting period, so new-store expansion is not a relevant decomposition component.

**Recommendation:** Investigate the product-level changes underlying the negative mix effect and assess whether growth in lower-priced products is also diluting gross margin. Use contribution to gross profit alongside sales volume to prioritize assortment decisions.

### Growth is concentrated in Art & Crafts

| Category          | Contribution to total YoY growth (percentage points) |
|-------------------|-----------------------------------------------------:|
| Art & Crafts      |                                               +24.20 |
| Toys              |                                                +5.38 |
| Sports & Outdoors |                                                +3.97 |
| Games             |                                                +3.16 |
| Electronics       |                                                -5.85 |

Art & Crafts contributes approximately 78% of net comparable revenue growth (24.20 / 30.86). Electronics offsets part of the gains despite being the highest-margin category over the full reporting period. These figures are contributions to total company growth, not category-specific growth rates.

**Recommendation:** Investigate the products driving Art & Crafts growth and the decline in Electronics. Examine product-level demand, availability and assortment changes before attributing the decline to any single cause.

## 3. Inventory Intelligence — operational opportunities

![Inventory Intelligence](../screenshots/inventory_intelligence.png)

### Shortage risk and excess coexist

| Indicator                                    | Snapshot result |
|----------------------------------------------|----------------:|
| Inventory value                              |    \$300,209.58 |
| Active inventory stockout rate               |           6.28% |
| Active inventory coverage                    |      13.93 days |
| Stockout pairs                               |              77 |
| Low-stock pairs                              |             287 |
| Excess-stock pairs                           |             136 |
| Positive-stock pairs without recent demand   |             366 |
| Estimated seven-day revenue exposure         |     \$37,507.48 |
| Excess inventory value                       |     \$21,857.38 |
| Replenishment recommendation (30-day target) |    32,789 units |

A total of 364 active store-product pairs are out of stock or below seven days of coverage, representing 29.7% of the 1,227 active observed pairs. At the same time, other pairs hold excess stock. This suggests an opportunity to review inventory allocation rather than applying a uniform increase in stock everywhere.

### Revenue exposure is concentrated

| Category          | Estimated revenue at risk (7 days) | Excess inventory value |
|-------------------|-----------------------------------:|-----------------------:|
| Toys              |                        \$14,163.11 |             \$9,127.95 |
| Art & Crafts      |                        \$12,586.60 |             \$1,887.53 |
| Sports & Outdoors |                         \$5,083.96 |             \$4,276.17 |
| Electronics       |                         \$3,819.03 |             \$1,947.73 |
| Games             |                         \$1,854.77 |             \$4,618.00 |

Toys and Art & Crafts account for approximately 71.3% of estimated seven-day revenue exposure. Toys also have the highest excess inventory value. Category-level shortages and excess can coexist because the underlying products and store locations differ.

**Recommendation:** Prioritize shortage review in Toys and Art & Crafts. Investigate potential transfers only between stores holding the same product and evaluate transport cost, lead time and local demand before transferring inventory. Category-level excess cannot automatically offset category-level shortages.

### Prioritize individual store-product pairs

| Store              | Product        | Days of supply | Estimated risk 7D |
|--------------------|----------------|---------------:|------------------:|
| Zacatecas 1        | Magic Sand     |           0.20 |        \$1,079.86 |
| Ciudad de Mexico 2 | Lego Bricks    |           0.57 |          \$909.11 |
| Hermosillo 2       | Lego Bricks    |           2.20 |          \$787.80 |
| Guanajuato 1       | Lego Bricks    |           1.94 |          \$727.82 |
| Culiacan 1         | Animal Figures |           0.00 |          \$681.98 |

The Inventory Action Center translates aggregate risk into a prioritized operational list. The estimated risk is not a confirmed loss and should be considered alongside margin, replenishment lead time and operational constraints.

## 4. Recommended action plan

| Priority    | Action                                                                         | Suggested success measure                                              |
|-------------|--------------------------------------------------------------------------------|------------------------------------------------------------------------|
| Immediate   | Review stockouts and near-term shortages, starting with highest exposure pairs | Active stockout rate; share of active pairs below seven days of supply |
| Immediate   | Investigate five recent-demand pairs without inventory records                 | Missing active inventory combinations                                  |
| Short term  | Assess same-product transfers and excess-stock disposition                     | Excess units/value; availability at receiving stores                   |
| Short term  | Review replenishment targets by product and location                           | Stock availability, working capital and forecast error                 |
| Medium term | Investigate product mix and Electronics decline                                | Comparable revenue, gross profit and margin by product                 |
| Medium term | Assess store productivity after accounting for operating costs                 | Store-level operating profit and revenue per store                     |

These success measures are proposed for future tracking. The dataset does not contain post-intervention observations, so no improvement, savings or recovered revenue is claimed.

## 5. Analytical limitations

The project uses static catalog prices and costs, one assumed inventory snapshot and a simple recent-sales demand proxy. Customer behavior, transaction baskets, operating expenses, supplier lead times, incoming inventory and true lost sales are not observed. Consequently, the findings support prioritization and further investigation rather than causal conclusions or definitive operational prescriptions.

See [Inventory Methodology](inventory_methodology.md) and [Validation](validation.md) for the assumptions and benchmark calculations.
