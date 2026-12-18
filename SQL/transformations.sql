-- CommerceIQ transformations: KPI views that mirror the DAX measures.

CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT
    d.year,
    d.month,
    d.month_year,
    d.year_month_sort,
    SUM(f.revenue)                                  AS total_revenue,
    COUNT(DISTINCT f.order_id)                      AS orders,
    SUM(f.revenue) / COUNT(DISTINCT f.order_id)     AS aov,
    SUM(f.gross_profit)                             AS gross_profit,
    SUM(f.gross_profit) / SUM(f.revenue)            AS gross_margin_pct,
    SUM(f.discount_amount)
        / (SUM(f.revenue) + SUM(f.discount_amount)) AS discount_pct
FROM fact_orders f
JOIN dim_date d ON d.date_key = f.order_date_key
GROUP BY d.year, d.month, d.month_year, d.year_month_sort;

CREATE OR REPLACE VIEW vw_monthly_sales_growth AS
SELECT
    *,
    LAG(total_revenue) OVER (ORDER BY year_month_sort)        AS revenue_prev_month,
    total_revenue / LAG(total_revenue) OVER (ORDER BY year_month_sort) - 1
                                                              AS revenue_mom_pct,
    LAG(total_revenue, 12) OVER (ORDER BY year_month_sort)    AS revenue_prev_year,
    total_revenue / LAG(total_revenue, 12) OVER (ORDER BY year_month_sort) - 1
                                                              AS revenue_yoy_pct
FROM vw_monthly_sales;

CREATE OR REPLACE VIEW vw_product_performance AS
SELECT
    p.category,
    p.subcategory,
    p.product_name,
    SUM(f.revenue)                       AS total_revenue,
    SUM(f.quantity)                      AS units_sold,
    SUM(f.gross_profit) / SUM(f.revenue) AS gross_margin_pct,
    COUNT(DISTINCT CASE WHEN f.is_returned THEN f.order_id END)::NUMERIC
        / COUNT(DISTINCT f.order_id)     AS return_rate
FROM fact_orders f
JOIN dim_product p ON p.product_key = f.product_key
GROUP BY p.category, p.subcategory, p.product_name;

CREATE OR REPLACE VIEW vw_customer_segments AS
WITH customer_orders AS (
    SELECT customer_key, COUNT(DISTINCT order_id) AS order_count,
           SUM(revenue) AS revenue
    FROM fact_orders
    GROUP BY customer_key
)
SELECT
    c.segment,
    COUNT(*)                                            AS customers,
    SUM(co.order_count)                                 AS orders,
    AVG(CASE WHEN co.order_count > 1 THEN 1.0 ELSE 0 END) AS repeat_customer_rate,
    SUM(co.revenue) / COUNT(*)                          AS revenue_per_customer
FROM customer_orders co
JOIN dim_customer c ON c.customer_key = co.customer_key
GROUP BY c.segment;

CREATE OR REPLACE VIEW vw_channel_funnel AS
SELECT
    ch.channel_name,
    ch.channel_group,
    SUM(t.sessions)                             AS sessions,
    SUM(t.add_to_carts)::NUMERIC / SUM(t.sessions) AS add_to_cart_rate,
    SUM(t.checkouts)::NUMERIC / SUM(t.sessions)    AS checkout_rate,
    SUM(t.marketing_spend)                      AS marketing_spend
FROM fact_channel_traffic t
JOIN dim_channel ch ON ch.channel_key = t.channel_key
GROUP BY ch.channel_name, ch.channel_group;

CREATE OR REPLACE VIEW vw_operations_by_city AS
SELECT
    g.city,
    g.state,
    COUNT(DISTINCT f.order_id) AS orders,
    COUNT(DISTINCT CASE WHEN f.is_returned THEN f.order_id END)::NUMERIC
        / COUNT(DISTINCT f.order_id) AS return_rate,
    AVG(f.delivery_days)             AS avg_delivery_days,
    AVG(CASE WHEN f.delivery_days <= 5 THEN 1.0 ELSE 0 END) AS on_time_delivery_pct
FROM fact_orders f
JOIN dim_geography g ON g.geography_key = f.geography_key
GROUP BY g.city, g.state;
