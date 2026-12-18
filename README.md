# CommerceIQ

E-commerce analytics in Power BI — built as a **Power BI Project (.pbip)**,
so the whole thing is plain text and lives properly in Git. No binary
`.pbix` black box: the semantic model is TMDL, the report is PBIR JSON,
one file per page, visual and table.

Two years of sample orders for an Indian online store (2024–2025):
15,589 orders, 21,807 order lines, ₹4.97 crore revenue, 6,966 customers
who actually ordered. The data is synthetic but shaped like the real
thing — festive-season spikes, weekend lift, fashion returning more
than everything else, a loyal core of repeat buyers (44.5% repeat rate)
and a long tail of one-time customers.

## Pages

| Page | What it answers |
|---|---|
| Executive Overview | Revenue, orders, AOV, margin, YoY, returns — the whole business on one screen |
| Sales Performance | Monthly revenue/profit, MoM and YoY growth, discounting, revenue by region |
| Product Insights | Category and subcategory performance, margin, top products, return rate by product |
| Customer Analytics | Segments, age groups, repeat rate, revenue per customer |
| Marketing & Channels | Sessions, funnel rates, conversion, ROAS and CAC proxy by channel |
| Operations & Returns | Return reasons, delivery time by city, on-time %, shipping cost |

## How to open it

1. Clone the repo.
2. In Power BI Desktop, turn on the project features if they are not
   already on: **File > Options and settings > Options > Preview
   features** — *Power BI Project (.pbip) save option*, *Store semantic
   model using TMDL format*, *Store reports using enhanced metadata
   format (PBIR)*.
3. Open `CommerceIQ.pbip`.
4. Point the data at your clone: **Transform data > Manage parameters**
   and set `DataFolder` to the full path of the `Data` folder in this
   repo (for example `C:\Users\you\CommerceIQ\Data`).
5. **Home > Refresh.** All seven tables load from the CSVs in `Data/`.

One honest caveat: this project was authored as text files and still
needs to be opened and tested in Power BI Desktop to certify the final
rendering. Once it renders cleanly there, exporting a `.pbix`
(**File > Save as**) is a sensible extra deliverable — the PBIP stays
the source of truth.

## Structure

```
CommerceIQ/
├── CommerceIQ.pbip                  <- open this
├── CommerceIQ.Report/               <- PBIR report (6 pages, 62 visuals)
│   ├── definition.pbir
│   ├── definition/                  <- report.json, pages/, visuals/
│   └── StaticResources/             <- custom theme
├── CommerceIQ.SemanticModel/        <- TMDL semantic model
│   ├── definition.pbism
│   └── definition/                  <- tables/, relationships, expressions
├── Data/                            <- sample CSVs the model loads
├── SQL/                             <- schema, KPI views, validation checks
├── Documentation/                   <- KPIs.md, DataModel.md
├── Scripts/validate_project.py      <- structural checks, no Power BI needed
└── Screenshots/                     <- add page exports after Desktop check
```

## Model in one line

Star schema: `FactOrders` (order-line grain) and `FactChannelTraffic`
(monthly sessions) against `DimDate`, `DimProduct`, `DimCustomer`,
`DimChannel` and `DimGeography`, with 35 DAX measures. Details in
[Documentation/DataModel.md](Documentation/DataModel.md) and
[Documentation/KPIs.md](Documentation/KPIs.md).

## SQL version

`SQL/schema.sql` recreates the same star schema in PostgreSQL,
`SQL/transformations.sql` builds KPI views that mirror the DAX
measures, and `SQL/validation.sql` checks foreign keys, revenue
arithmetic, return reasons, date continuity and the traffic funnel.
Load the CSVs from `Data/` and run them in that order.

## Checking the project without Power BI

```
python Scripts/validate_project.py
```

It verifies that every JSON file parses, visual field references point
at real measures/columns, CSV headers match the Power Query types and
TMDL columns, and the SQL tables match the model.
