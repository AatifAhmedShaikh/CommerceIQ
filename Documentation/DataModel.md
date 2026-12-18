# CommerceIQ data model

Star schema, import mode, loaded from the CSVs in `../Data` through
Power Query. The folder path is the `DataFolder` parameter
(`CommerceIQ.SemanticModel/definition/expressions.tmdl`) — change it
once and every partition follows.

## Tables

| Table | Grain | Rows (sample) | Key columns |
|---|---|---|---|
| FactOrders | One row per order line | 21,807 | OrderLineKey, OrderID, keys to all dimensions, Quantity, UnitPrice, DiscountAmount, Revenue, CostAmount, GrossProfit, ShippingCost, MarketingCost, DeliveryDays, IsReturned, ReturnReason, PaymentMethod, OrderStatus |
| FactChannelTraffic | One row per month × channel | 120 | MonthDateKey, ChannelKey, Sessions, AddToCarts, Checkouts, MarketingSpend |
| DimDate | One row per day, 2024–2025 | 731 | DateKey (yyyymmdd), Date, Year, Quarter, MonthName, MonthYear, FiscalYear (Apr–Mar) |
| DimProduct | One row per product | 60 | ProductKey, ProductName, Category, Subcategory, Brand, ListPrice, UnitCost |
| DimCustomer | One row per registered customer | 12,000 | CustomerKey, Segment, Gender, AgeGroup, SignupDate, GeographyKey |
| DimChannel | One row per channel | 5 | ChannelKey, ChannelName, ChannelGroup, IsPaid |
| DimGeography | One row per city | 16 | GeographyKey, City, State, Region, Country |

Only 6,966 of the 12,000 registered customers ordered in the sample
period — that gap is deliberate, it is what a real customer table
looks like.

## Relationships

All single-direction, dimension → fact:

- DimDate[DateKey] → FactOrders[OrderDateKey]
- DimDate[DateKey] → FactChannelTraffic[MonthDateKey] (first of month)
- DimProduct[ProductKey] → FactOrders[ProductKey]
- DimCustomer[CustomerKey] → FactOrders[CustomerKey]
- DimChannel[ChannelKey] → FactOrders[ChannelKey] and FactChannelTraffic[ChannelKey]
- DimGeography[GeographyKey] → FactOrders[GeographyKey]

DimCustomer also carries a GeographyKey (home city). It is not related
to DimGeography on purpose: FactOrders[GeographyKey] is the delivery
city, and relating both would create an ambiguous filter path. Use
`USERELATIONSHIP` in DAX if home-city analysis is ever needed.

## Hierarchies

- DimDate: Calendar (Year → QuarterLabel → MonthName → Date)
- DimProduct: Product Hierarchy (Category → Subcategory → ProductName)
- DimGeography: Geography Hierarchy (Country → Region → State → City)

MonthName sorts by Month, MonthYear sorts by YearMonthSort, so charts
stay chronological instead of alphabetical.

## Conventions

- Keys are hidden; measures are explicit DAX (35 of them, on
  FactOrders, in display folders) — no implicit summarisation.
- Revenue is after discount and before returns; Net Revenue removes
  returned lines. Gross profit is revenue minus product cost only
  (shipping and marketing sit in their own measures).
- Sample data is synthetic and seeded, with growth, festive-season
  (Oct–Nov) and sale (Jul) spikes, weekend lift, and higher return
  rates for Fashion. Treat absolute numbers as illustrative.
