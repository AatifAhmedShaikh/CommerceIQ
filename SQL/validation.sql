-- CommerceIQ validation checks. Every query should return 0 problem rows
-- (or the expected value noted beside it).

-- 1. Orphan foreign keys in fact_orders
SELECT COUNT(*) AS orphan_date_keys FROM fact_orders f
LEFT JOIN dim_date d ON d.date_key = f.order_date_key WHERE d.date_key IS NULL;
SELECT COUNT(*) AS orphan_product_keys FROM fact_orders f
LEFT JOIN dim_product p ON p.product_key = f.product_key WHERE p.product_key IS NULL;
SELECT COUNT(*) AS orphan_customer_keys FROM fact_orders f
LEFT JOIN dim_customer c ON c.customer_key = f.customer_key WHERE c.customer_key IS NULL;
SELECT COUNT(*) AS orphan_channel_keys FROM fact_orders f
LEFT JOIN dim_channel ch ON ch.channel_key = f.channel_key WHERE ch.channel_key IS NULL;
SELECT COUNT(*) AS orphan_geography_keys FROM fact_orders f
LEFT JOIN dim_geography g ON g.geography_key = f.geography_key WHERE g.geography_key IS NULL;

-- 2. Revenue arithmetic: revenue = quantity * unit_price - discount (2dp rounding)
SELECT COUNT(*) AS bad_revenue_rows FROM fact_orders
WHERE ABS(revenue - (quantity * unit_price - discount_amount)) > 0.02;

-- 3. Profit arithmetic: gross_profit = revenue - cost_amount
SELECT COUNT(*) AS bad_profit_rows FROM fact_orders
WHERE ABS(gross_profit - (revenue - cost_amount)) > 0.02;

-- 4. Returned lines must carry a reason; non-returned lines must not
SELECT COUNT(*) AS bad_return_rows FROM fact_orders
WHERE (is_returned AND (return_reason IS NULL OR return_reason = ''))
   OR (NOT is_returned AND return_reason IS NOT NULL AND return_reason <> '');

-- 5. Date dimension must be continuous with no gaps
SELECT COUNT(*) AS date_gaps FROM (
    SELECT date, LEAD(date) OVER (ORDER BY date) AS next_date FROM dim_date
) s WHERE next_date <> date + INTERVAL '1 day';

-- 6. Traffic funnel must be monotone: sessions >= add_to_carts >= checkouts
SELECT COUNT(*) AS bad_funnel_rows FROM fact_channel_traffic
WHERE add_to_carts > sessions OR checkouts > add_to_carts;

-- 7. Headline totals (compare with the Executive Overview cards)
SELECT SUM(revenue) AS total_revenue,
       COUNT(DISTINCT order_id) AS orders,
       SUM(revenue) / COUNT(DISTINCT order_id) AS aov
FROM fact_orders;
