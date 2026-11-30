/* ==========================================================================
   6. CHECKS
   Expected counts: 11, 51, 118, 20652, 65752, 180519, 466728.
   Expected: logs_without_category = 26006 (Featured Shops), logs_without_product = 36808 (4 truncated product names).
   ========================================================================== */
USE SupplyChain_DB;
GO

SELECT 'dim_department' AS tbl, COUNT(*) AS n FROM dbo.dim_department   UNION ALL
SELECT 'dim_category',          COUNT(*)      FROM dbo.dim_category     UNION ALL
SELECT 'dim_product',           COUNT(*)      FROM dbo.dim_product      UNION ALL
SELECT 'dim_customer',          COUNT(*)      FROM dbo.dim_customer     UNION ALL
SELECT 'fact_orders',           COUNT(*)      FROM dbo.fact_orders      UNION ALL
SELECT 'fact_order_items',      COUNT(*)      FROM dbo.fact_order_items UNION ALL
SELECT 'web_logs',              COUNT(*)      FROM dbo.web_logs;

SELECT
    SUM(CASE WHEN category_id     IS NULL THEN 1 ELSE 0 END) AS logs_without_category,
    SUM(CASE WHEN product_card_id IS NULL THEN 1 ELSE 0 END) AS logs_without_product
FROM dbo.web_logs;
