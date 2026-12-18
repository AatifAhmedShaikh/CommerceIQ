-- CommerceIQ star schema (PostgreSQL / standard SQL)
-- Load the CSVs in ../Data into these tables, then run transformations.sql.

CREATE TABLE dim_date (
    date_key        INTEGER PRIMARY KEY,
    date            DATE NOT NULL,
    year            INTEGER NOT NULL,
    quarter         INTEGER NOT NULL,
    quarter_label   VARCHAR(10) NOT NULL,
    month           INTEGER NOT NULL,
    month_name      VARCHAR(20) NOT NULL,
    month_year      VARCHAR(20) NOT NULL,
    year_month_sort INTEGER NOT NULL,
    week_of_year    INTEGER NOT NULL,
    day             INTEGER NOT NULL,
    day_name        VARCHAR(20) NOT NULL,
    is_weekend      BOOLEAN NOT NULL,
    fiscal_year     VARCHAR(10) NOT NULL
);

CREATE TABLE dim_product (
    product_key  INTEGER PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category     VARCHAR(60) NOT NULL,
    subcategory  VARCHAR(60) NOT NULL,
    brand        VARCHAR(60) NOT NULL,
    list_price   NUMERIC(12,2) NOT NULL,
    unit_cost    NUMERIC(12,2) NOT NULL
);

CREATE TABLE dim_geography (
    geography_key INTEGER PRIMARY KEY,
    city          VARCHAR(60) NOT NULL,
    state         VARCHAR(60) NOT NULL,
    region        VARCHAR(30) NOT NULL,
    country       VARCHAR(60) NOT NULL
);

CREATE TABLE dim_customer (
    customer_key  INTEGER PRIMARY KEY,
    customer_name VARCHAR(120) NOT NULL,
    segment       VARCHAR(30) NOT NULL,
    gender        VARCHAR(20) NOT NULL,
    age_group     VARCHAR(10) NOT NULL,
    signup_date   DATE NOT NULL,
    geography_key INTEGER NOT NULL REFERENCES dim_geography (geography_key)
);

CREATE TABLE dim_channel (
    channel_key   INTEGER PRIMARY KEY,
    channel_name  VARCHAR(60) NOT NULL,
    channel_group VARCHAR(30) NOT NULL,
    is_paid       BOOLEAN NOT NULL
);

CREATE TABLE fact_orders (
    order_line_key INTEGER PRIMARY KEY,
    order_id       VARCHAR(20) NOT NULL,
    order_date_key INTEGER NOT NULL REFERENCES dim_date (date_key),
    product_key    INTEGER NOT NULL REFERENCES dim_product (product_key),
    customer_key   INTEGER NOT NULL REFERENCES dim_customer (customer_key),
    channel_key    INTEGER NOT NULL REFERENCES dim_channel (channel_key),
    geography_key  INTEGER NOT NULL REFERENCES dim_geography (geography_key),
    quantity       INTEGER NOT NULL,
    unit_price     NUMERIC(12,2) NOT NULL,
    discount_amount NUMERIC(12,2) NOT NULL,
    revenue        NUMERIC(12,2) NOT NULL,
    cost_amount    NUMERIC(12,2) NOT NULL,
    gross_profit   NUMERIC(12,2) NOT NULL,
    shipping_cost  NUMERIC(12,2) NOT NULL,
    marketing_cost NUMERIC(12,2) NOT NULL,
    delivery_days  INTEGER NOT NULL,
    is_returned    BOOLEAN NOT NULL,
    return_reason  VARCHAR(60),
    payment_method VARCHAR(30) NOT NULL,
    order_status   VARCHAR(30) NOT NULL
);

CREATE TABLE fact_channel_traffic (
    month_date_key INTEGER NOT NULL REFERENCES dim_date (date_key),
    channel_key    INTEGER NOT NULL REFERENCES dim_channel (channel_key),
    sessions       INTEGER NOT NULL,
    add_to_carts   INTEGER NOT NULL,
    checkouts      INTEGER NOT NULL,
    marketing_spend NUMERIC(12,2) NOT NULL,
    PRIMARY KEY (month_date_key, channel_key)
);

CREATE INDEX idx_fact_orders_date     ON fact_orders (order_date_key);
CREATE INDEX idx_fact_orders_product  ON fact_orders (product_key);
CREATE INDEX idx_fact_orders_customer ON fact_orders (customer_key);
CREATE INDEX idx_fact_orders_channel  ON fact_orders (channel_key);
