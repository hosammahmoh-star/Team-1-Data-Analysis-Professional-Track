/* ==========================================================================
   7. VIEWS (valid-orders definition)
   ========================================================================== */
﻿USE SupplyChain_DB;
GO

/* =========================================================
   1) vw_orders_enriched: one row per order with the OTIF flags
   ========================================================= */
CREATE OR ALTER VIEW dbo.vw_orders_enriched AS
SELECT
    o.order_id,
    o.order_date,
    o.shipping_date,
    o.customer_id,
    c.customer_segment,
    c.latitude  AS customer_latitude,
    c.longitude AS customer_longitude,
    o.payment_type,
    o.order_status,
    o.delivery_status,
    o.late_delivery_risk,
    o.shipping_mode,
    o.days_for_shipping_real,
    o.days_for_shipment_scheduled,
    o.market,
    o.order_region,
    o.order_country,
    o.order_state,
    o.order_city,

    -- On-time at order level
    CASE
        WHEN o.delivery_status IN (N'Advance shipping', N'Shipping on time') THEN 1
        ELSE 0
    END AS is_on_time,

    -- In-full (approximation): canceled and fraud orders are excluded
    CASE
        WHEN o.order_status NOT IN (N'CANCELED', N'SUSPECTED_FRAUD') THEN 1
        ELSE 0
    END AS is_in_full,

    -- OTIF = both conditions together
    CASE
        WHEN o.delivery_status IN (N'Advance shipping', N'Shipping on time')
         AND o.order_status NOT IN (N'CANCELED', N'SUSPECTED_FRAUD') THEN 1
        ELSE 0
    END AS is_otif,

    -- Delay in days (early orders count as 0)
    CASE
        WHEN ISNULL(
            o.shipping_delay_days,
            o.days_for_shipping_real - o.days_for_shipment_scheduled
        ) > 0
        THEN ISNULL(
            o.shipping_delay_days,
            o.days_for_shipping_real - o.days_for_shipment_scheduled
        )
        ELSE 0
    END AS delay_days

FROM dbo.fact_orders AS o
LEFT JOIN dbo.dim_customer AS c
    ON o.customer_id = c.customer_id;
GO


/* =========================================================
   2) vw_otif_summary: OTIF by month, shipping mode, market, region and country
   ========================================================= */
CREATE OR ALTER VIEW dbo.vw_otif_summary AS
SELECT
    CAST(DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS DATE) AS order_month,
    shipping_mode,
    market,
    order_region,
    order_country,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(is_on_time) AS on_time_orders,
    SUM(is_in_full) AS in_full_orders,
    SUM(is_otif)    AS otif_orders,
    CAST(100.0 * SUM(is_on_time) / NULLIF(SUM(is_in_full), 0) AS DECIMAL(6,2)) AS on_time_rate_pct,
    CAST(100.0 * SUM(is_in_full) / NULLIF(COUNT(DISTINCT order_id), 0) AS DECIMAL(6,2)) AS in_full_rate_pct,
    CAST(100.0 * SUM(is_otif)    / NULLIF(SUM(is_in_full), 0) AS DECIMAL(6,2)) AS otif_rate_pct,
    CAST(AVG(CAST(delay_days AS FLOAT)) AS DECIMAL(6,2)) AS avg_delay_days
FROM dbo.vw_orders_enriched
GROUP BY
    CAST(DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS DATE),
    shipping_mode,
    market,
    order_region,
    order_country;
GO


/* =========================================================
   3) vw_bottlenecks: worst cities and products by delay (minimum 30 orders)
   ========================================================= */
CREATE OR ALTER VIEW dbo.vw_bottlenecks AS
SELECT
    N'Geography' AS bottleneck_type,
    order_country,
    order_state,
    order_city AS bottleneck_entity,
    COUNT(DISTINCT order_id) AS total_orders,
    CAST(AVG(CAST(delay_days AS FLOAT)) AS DECIMAL(6,2)) AS avg_delay_days,
    CAST(100.0 * (1.0 - (1.0 * SUM(is_otif) / NULLIF(SUM(is_in_full), 0))) AS DECIMAL(6,2)) AS otif_miss_rate_pct
FROM dbo.vw_orders_enriched
GROUP BY
    order_country,
    order_state,
    order_city
HAVING COUNT(DISTINCT order_id) >= 30

UNION ALL

SELECT
    N'Product' AS bottleneck_type,
    oe.order_country,
    oe.order_state,
    ISNULL(dp.product_name, CAST(oi.product_card_id AS NVARCHAR(100))) AS bottleneck_entity,
    COUNT(DISTINCT oe.order_id) AS total_orders,
    CAST(AVG(CAST(oe.delay_days AS FLOAT)) AS DECIMAL(6,2)) AS avg_delay_days,
    CAST(100.0 * (1.0 - (1.0 * SUM(oe.is_otif) / NULLIF(SUM(oe.is_in_full), 0))) AS DECIMAL(6,2)) AS otif_miss_rate_pct
FROM dbo.vw_orders_enriched AS oe
INNER JOIN (
    SELECT DISTINCT order_id, product_card_id
    FROM dbo.fact_order_items
) AS oi
    ON oe.order_id = oi.order_id
LEFT JOIN dbo.dim_product AS dp
    ON oi.product_card_id = dp.product_card_id
GROUP BY
    oe.order_country,
    oe.order_state,
    ISNULL(dp.product_name, CAST(oi.product_card_id AS NVARCHAR(100)))
HAVING COUNT(DISTINCT oe.order_id) >= 30;
GO


/* =========================================================
   4) vw_web_funnel: page views against add-to-cart by department and category
   ========================================================= */
CREATE OR ALTER VIEW dbo.vw_web_funnel AS
SELECT
    CAST(DATEFROMPARTS(YEAR(wl.log_date), MONTH(wl.log_date), 1) AS DATE) AS log_month,
    ISNULL(dd.department_name, N'Unassigned / NULL') AS department_name,
    ISNULL(dc.category_name,   N'Unassigned / NULL') AS category_name,
    COUNT(*) AS total_events,
    SUM(CASE WHEN LOWER(wl.action) LIKE N'%view%' THEN 1 ELSE 0 END) AS page_views,
    SUM(CASE WHEN LOWER(wl.action) LIKE N'%cart%' THEN 1 ELSE 0 END) AS add_to_cart_events,
    CAST(
        100.0 * SUM(CASE WHEN LOWER(wl.action) LIKE N'%cart%' THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN LOWER(wl.action) LIKE N'%view%' THEN 1 ELSE 0 END), 0)
        AS DECIMAL(6,2)
    ) AS view_to_cart_rate_pct
FROM dbo.web_logs AS wl
LEFT JOIN dbo.dim_product AS dp
    ON wl.product_card_id = dp.product_card_id
LEFT JOIN dbo.dim_category AS dc
    ON ISNULL(wl.category_id, dp.category_id) = dc.category_id
LEFT JOIN dbo.dim_department AS dd
    ON ISNULL(wl.department_id, dc.department_id) = dd.department_id
WHERE wl.log_date >= '2017-09-01'
  AND wl.log_date <  '2018-02-01'
GROUP BY
    CAST(DATEFROMPARTS(YEAR(wl.log_date), MONTH(wl.log_date), 1) AS DATE),
    ISNULL(dd.department_name, N'Unassigned / NULL'),
    ISNULL(dc.category_name,   N'Unassigned / NULL');
GO
