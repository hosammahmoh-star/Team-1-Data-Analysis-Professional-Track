/* ==========================================================================
   8. ANALYSIS QUERIES
   ========================================================================== */
USE SupplyChain_DB;
GO

-- Query 1: OTIF by shipping mode. Expected: Standard 60.15, Same Day 51.63, Second 20.01, First Class 0.00
SELECT
    shipping_mode,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(is_on_time) AS on_time_orders,
    SUM(is_in_full) AS in_full_orders,
    SUM(is_otif)    AS otif_orders,
    CAST(100.0 * SUM(is_otif) / NULLIF(SUM(is_in_full), 0) AS DECIMAL(6,2)) AS otif_pct
FROM dbo.vw_orders_enriched
GROUP BY shipping_mode
ORDER BY otif_pct DESC;

-- Query 2: CTE + RANK + rolling 3-month average
WITH monthly_otif AS (
    SELECT
        CAST(DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS DATE) AS order_month,
        shipping_mode,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(is_otif) AS otif_orders,
        CAST(100.0 * SUM(is_otif) / NULLIF(SUM(is_in_full), 0) AS DECIMAL(6,2)) AS otif_pct
    FROM dbo.vw_orders_enriched
    GROUP BY
        CAST(DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS DATE),
        shipping_mode
)
SELECT
    order_month,
    shipping_mode,
    total_orders,
    otif_orders,
    otif_pct,
    RANK() OVER (
        PARTITION BY order_month
        ORDER BY otif_pct DESC, total_orders DESC
    ) AS monthly_rank,
    CAST(
        AVG(CAST(otif_pct AS FLOAT)) OVER (
            PARTITION BY shipping_mode
            ORDER BY order_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS DECIMAL(6,2)
    ) AS rolling_3m_otif_pct,
    CASE
        WHEN shipping_mode = N'First Class' AND otif_pct = 0 THEN N'Critical Finding: 0% OTIF'
        WHEN otif_pct >= 80 THEN N'Healthy'
        WHEN otif_pct >= 50 THEN N'Needs Attention'
        ELSE N'Critical'
    END AS status_flag
FROM monthly_otif
ORDER BY order_month, monthly_rank;
GO

-- Query 3: subquery + DENSE_RANK, countries with above-average delay
WITH country_delay AS (
    SELECT
        market,
        order_country,
        COUNT(DISTINCT order_id) AS total_orders,
        CAST(AVG(CAST(delay_days AS FLOAT)) AS DECIMAL(6,2)) AS avg_delay_days,
        CAST(100.0 * SUM(is_otif) / NULLIF(SUM(is_in_full), 0) AS DECIMAL(6,2)) AS otif_pct
    FROM dbo.vw_orders_enriched
    GROUP BY
        market,
        order_country
    HAVING COUNT(DISTINCT order_id) >= 25
)
SELECT
    market,
    order_country,
    total_orders,
    avg_delay_days,
    (
        SELECT CAST(AVG(CAST(delay_days AS FLOAT)) AS DECIMAL(6,2))
        FROM dbo.vw_orders_enriched
    ) AS global_avg_delay_days,
    otif_pct,
    DENSE_RANK() OVER (
        PARTITION BY market
        ORDER BY avg_delay_days DESC
    ) AS delay_rank_in_market
FROM country_delay
WHERE avg_delay_days > (
    SELECT AVG(CAST(delay_days AS FLOAT))
    FROM dbo.vw_orders_enriched
)
ORDER BY
    market,
    delay_rank_in_market;
GO
