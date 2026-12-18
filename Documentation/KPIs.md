# CommerceIQ KPIs

All measures live on `FactOrders` in the semantic model, grouped into
display folders. Currency is INR.

## Revenue
| Measure | Definition |
|---|---|
| Total Revenue | `SUM(FactOrders[Revenue])` — after discount, before returns |
| Net Revenue | Total Revenue − Returned Revenue |
| Returned Revenue | Revenue on returned order lines |
| Discount Amount / Discount % | Discount given; as a share of gross sales (revenue + discount) |
| Revenue Share % | Share of total across product, channel and geography |
| Top Product / Category Revenue | Best product/category revenue in the current filter context |

## Orders
| Measure | Definition |
|---|---|
| Orders | Distinct `OrderID` |
| Units Sold | Sum of quantity |
| AOV | Total Revenue / Orders |

## Profit
| Measure | Definition |
|---|---|
| Gross Profit | Revenue − product cost |
| Gross Margin % | Gross Profit / Total Revenue |
| Total Cost | Sum of product cost |

## Customers
| Measure | Definition |
|---|---|
| Customers | Distinct customers who ordered |
| Repeat Customers | Customers with more than one order in context |
| Repeat Customer Rate | Repeat Customers / Customers |
| Revenue per Customer, Orders per Customer | Per ordering customer |

Note: repeat rate depends on the filter context. Unfiltered it is the
share of customers with 2+ orders across 2024–2025 (44.5% in the
sample data); filtered to one month it means 2+ orders that month.

## Time intelligence
| Measure | Definition |
|---|---|
| Revenue Previous Month / MoM % | `DATEADD(DimDate[Date], -1, MONTH)` |
| Revenue Previous Year / YoY % | `SAMEPERIODLASTYEAR(DimDate[Date])` |

These need `DimDate` marked as the date table (it is, via
`dataCategory: Time`) and a continuous date range (2024-01-01 to
2025-12-31, no gaps).

## Marketing
| Measure | Definition |
|---|---|
| Sessions | From `FactChannelTraffic` (monthly, by channel) |
| Add to Cart Rate / Checkout Rate | Funnel steps per session |
| Conversion Rate | Orders / Sessions |
| Marketing Spend | Channel spend from `FactChannelTraffic` |
| ROAS | Total Revenue / Marketing Spend |
| CAC Proxy | Marketing Spend / ordering customers |

Conversion Rate and CAC are proxies: orders and sessions are aggregated
separately (order lines vs monthly channel traffic), and CAC here is
spend per ordering customer, not per *new* customer. They are fine for
comparing channels, not for finance-grade attribution.

## Operations & returns
| Measure | Definition |
|---|---|
| Returned Orders | Orders with at least one returned line |
| Return Rate | Returned Orders / Orders |
| Avg Delivery Days | Mean delivery time |
| On-Time Delivery % | Order lines delivered within 5 days |
| Shipping Cost | Shipping charged on orders |
