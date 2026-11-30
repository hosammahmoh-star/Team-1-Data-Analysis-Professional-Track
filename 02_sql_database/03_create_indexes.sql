/* ==========================================================================
   5. INDEXES
   ========================================================================== */
USE SupplyChain_DB;
GO

CREATE INDEX IX_fact_orders_customer ON dbo.fact_orders (customer_id);
CREATE INDEX IX_fact_orders_date     ON dbo.fact_orders (order_date);
CREATE INDEX IX_items_order          ON dbo.fact_order_items (order_id);
CREATE INDEX IX_items_product        ON dbo.fact_order_items (product_card_id);
CREATE INDEX IX_web_logs_product     ON dbo.web_logs (product_card_id);
CREATE INDEX IX_web_logs_category    ON dbo.web_logs (category_id);
CREATE INDEX IX_web_logs_date        ON dbo.web_logs (log_date);
GO
