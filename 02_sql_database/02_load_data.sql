/* ==========================================================================
   4. LOAD DATA: fill the tables from the staging tables
   ========================================================================== */
USE SupplyChain_DB;
GO

INSERT INTO dbo.dim_department (department_id, department_name)
SELECT DISTINCT department_id, department_name
FROM dbo.stg_dataco;
GO

INSERT INTO dbo.dim_category (category_id, category_name, department_id)
SELECT DISTINCT category_id, category_name, department_id
FROM dbo.stg_dataco;
GO

INSERT INTO dbo.dim_product (product_card_id, product_name, product_price, category_id)
SELECT DISTINCT product_card_id, product_name, product_price, category_id
FROM dbo.stg_dataco;
GO

INSERT INTO dbo.dim_customer
    (customer_id, customer_fname, customer_lname, customer_segment, customer_city,
     customer_state, customer_country, customer_street, customer_zipcode, latitude, longitude)
SELECT DISTINCT
    customer_id, customer_fname, customer_lname, customer_segment, customer_city,
    customer_state, customer_country, customer_street,
    RIGHT('00000' + CAST(customer_zipcode AS VARCHAR(10)), 5),
    latitude, longitude
FROM dbo.stg_dataco;
GO

INSERT INTO dbo.fact_orders
    (order_id, order_date, shipping_date, customer_id, payment_type, order_status,
     delivery_status, late_delivery_risk, shipping_mode, days_for_shipping_real,
     days_for_shipment_scheduled, shipping_delay_days, market, order_region,
     order_country, order_state, order_city)
SELECT DISTINCT
    order_id,
    TRY_CAST(order_date AS DATETIME2(0)),
    TRY_CAST(shipping_date AS DATETIME2(0)),
    customer_id, payment_type, order_status, delivery_status,
    CAST(late_delivery_risk AS BIT),
    shipping_mode, days_for_shipping_real, days_for_shipment_scheduled, shipping_delay_days,
    market, order_region, order_country, order_state, order_city
FROM dbo.stg_dataco;
GO

INSERT INTO dbo.fact_order_items
    (order_item_id, order_id, product_card_id, quantity, sales, discount,
     discount_rate, item_total, profit, profit_ratio)
SELECT
    order_item_id, order_id, product_card_id, order_item_quantity, sales,
    order_item_discount, order_item_discount_rate, order_item_total,
    order_profit_per_order, order_item_profit_ratio
FROM dbo.stg_dataco;
GO

INSERT INTO dbo.web_logs
    (log_timestamp, log_date, department_id, category_id, product_card_id,
     product_name, action, ip_address, is_private_ip)
SELECT
    TRY_CAST(l.[timestamp] AS DATETIME2(0)),
    CAST(TRY_CAST(l.[timestamp] AS DATETIME2(0)) AS DATE),
    dep.department_id,
    c.category_id,
    p.product_card_id,
    l.product,
    l.action,
    l.ip,
    CASE WHEN CAST(l.is_private_ip AS NVARCHAR(10)) IN (N'1', N'TRUE', N'True', N'true')
         THEN 1 ELSE 0 END
FROM dbo.stg_logs AS l
LEFT JOIN dbo.dim_department AS dep ON dep.department_name = l.department
LEFT JOIN dbo.dim_category   AS c   ON c.category_name = l.category
                                   AND c.department_id = dep.department_id
LEFT JOIN dbo.dim_product    AS p   ON p.product_name = l.product;
GO
