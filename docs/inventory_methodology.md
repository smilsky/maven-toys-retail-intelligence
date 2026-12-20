# Inventory Methodology

## 1. Objective and scope

The Inventory Intelligence report estimates stock coverage, shortage exposure and replenishment needs for a single inventory snapshot. The unit of analysis is a store-product combination. It is a deterministic decision-support model, not an inventory forecasting or optimization engine with known service-level targets.

![Inventory Intelligence](../screenshots/inventory_intelligence.png)

## 2. Parameters

| Parameter                | Value                                             | Rationale                                                          |
|--------------------------|---------------------------------------------------|--------------------------------------------------------------------|
| Snapshot date            | October 1, 2023 (assumed)                         | Immediately after the final observed sales date                    |
| Demand estimation window | 30 calendar days                                  | Recent observed sales as a simple demand proxy                     |
| Low stock threshold      | Below 7 days of supply                            | Flags near-term shortage exposure                                  |
| Replenishment target     | 30 days by default; adjustable from 14 to 60 days | Supports what-if planning                                          |
| Excess stock threshold   | Above 60 days of supply                           | Flags stock exceeding two months of estimated demand               |
| Revenue risk horizon     | 7 calendar days                                   | Short-term potential revenue exposure                              |
| Granularity              | Store × Product                                   | Prevents stock in one location from offsetting shortages elsewhere |

These are analytical assumptions, not official Maven Toys inventory policies. The snapshot date is not supplied in the source data. The demand window is September 1–30, 2023 inclusive.

![Methodology panel](../screenshots/inventory_methodology.png)

## 3. Demand estimation and stock coverage

For an observed store-product pair, let `S` be stock on hand, `U30` be units sold in the preceding 30 calendar days, `v` be estimated daily sales velocity, `c` be catalog unit cost and `p` be catalog selling price.

``` text
v = U30 / 30
Days of supply = S / v, when v > 0
```

Days of supply estimates how long current inventory would last if the recent average sales rate continued and no new stock arrived. Calendar days provide a common unit for comparing products with different sales velocities. A product selling 10 units per day and holding 20 units has two days of supply; a product selling one unit per day with the same stock has 20 days of supply.

For pairs with no recent demand, days of supply is undefined. They are classified separately rather than assigned zero or infinite coverage.

### Aggregate days of supply

The aggregate KPI uses only observed inventory pairs with positive recent demand:

``` text
Aggregate days of supply = Sum of active-pair stock / Sum of active-pair daily velocity
```

This is a velocity-weighted coverage measure, not the arithmetic mean of individual coverage values. At the unfiltered snapshot, 24,205 units across active inventory pairs divided by 52,122 / 30 units per day produces 13.93 days. The overall 30-day sales volume of 52,152 includes 30 units sold in five pairs without inventory observations; those pairs are excluded from this coverage denominator.

## 4. Inventory health classification

Classification is mutually exclusive and evaluated in the following priority order.

| Status            | Condition                                                      |
|-------------------|----------------------------------------------------------------|
| Missing inventory | No inventory record for the evaluated pair                     |
| Stockout          | Positive recent demand and zero stock                          |
| Low stock         | Positive demand, positive stock and days of supply below 7     |
| Excess stock      | Positive demand and days of supply above 60                    |
| Healthy           | Positive demand and days of supply from 7 through 60 inclusive |
| No recent demand  | No recent sales and positive stock                             |
| Inactive          | No recent sales and zero stock                                 |

The Inventory Health Distribution counts observed inventory pairs. Missing pairs are tracked separately and are not included in the observed inventory distribution.

``` text
Stockout rate = Active stockout pairs / Observed inventory pairs with positive recent demand
```

The reported stockout rate is 77 / 1,227 = 6.28%. The donut chart's stockout share is 77 / 1,593 = 4.83%, because it uses all observed inventory pairs as its denominator. These are different metrics and both are valid.

## 5. Replenishment planning

Let `T` be the selected target days of supply.

``` text
Target stock = Ceiling(v × T)
Recommended replenishment units = Max(0, Target stock - S)
```

The ceiling rounds the target up to a whole unit. A 30-day target estimates the quantity required to bring current stock up to 30 days of recent demand. It is not a prediction of the exact purchase order quantity.

The recommendation is calculated separately for each observed pair and then summed. At the default target, the total is 32,789 units. The parameter changes this recommendation, but does not change the actual stock, inventory value, fixed health thresholds or seven-day revenue risk.

## 6. Excess inventory

For pairs with positive recent demand:

``` text
Excess units = Max(0, S - v × 60)
Excess inventory value = Excess units × c
```

The excess value represents the catalog acquisition cost of stock above the fixed 60-day threshold. It is not a confirmed write-off or cash saving. Pairs without recent demand are classified separately and excluded from this excess calculation, because no reliable demand-based stock target can be inferred for them. Their stock may warrant a separate slow-moving inventory review.

At the snapshot, the model identifies 2,162 excess units valued at \$21,857.38.

## 7. Estimated revenue at risk

``` text
Estimated seven-day demand = v × 7
Estimated unmet demand = Max(0, v × 7 - S)
Revenue at risk 7D = Estimated unmet demand × p
```

The estimate assumes a constant sales velocity and no replenishment or stock transfers during the seven-day horizon. Fractional expected demand is retained for monetary estimation. The calculation uses catalog selling prices, not gross profit per unit.

Example: Magic Sand at Zacatecas 1 has 298 units sold over 30 days, two units on hand and a daily velocity of 9.93. Its coverage is approximately 0.20 days. At a 30-day target, the replenishment recommendation is 296 units and estimated seven-day revenue exposure is \$1,079.86.

The total estimated revenue exposure across observed pairs is \$37,507.48. This is a scenario-based opportunity-risk indicator, not recorded lost revenue or a statistically calibrated forecast.

## 8. Missing inventory coverage

A missing inventory record is not equivalent to a confirmed zero-stock record. Of 1,631 historical sales pairs, 41 lack inventory records; five of these had sales in the demand estimation window. Missing pairs are flagged separately and excluded from inventory-dependent shortage and replenishment totals. This avoids assigning an unsupported stock quantity but may omit genuine shortage exposure.

## 9. Limitations and future improvements

- Observed sales are a proxy for demand and may underestimate true demand when products were unavailable.
- The source contains one inventory snapshot; historical stockouts, inventory turnover over time and stock movements cannot be measured reliably.
- Seasonality, promotions, supplier lead times, safety stock, incoming purchase orders and minimum order quantities are unavailable.
- No transfer costs, capacity constraints or service-level objectives are provided.
- Replenishment targets and excess thresholds are independent planning assumptions, not an optimized inventory policy.

A production implementation should incorporate inventory history, availability-adjusted demand forecasts, supplier lead times, service levels, purchase orders and transfer feasibility before generating operational purchase recommendations.
