/* ==========================================================================
   2. STAGING: load the two cleaned CSV files as text
   Change the two paths below. Expected row counts: 180519 and 466728.
   ========================================================================== */
USE SupplyChain_DB;
GO

DROP TABLE IF EXISTS dbo.stg_dataco;
DROP TABLE IF EXISTS dbo.stg_logs;
GO

CREATE TABLE dbo.stg_dataco (
    [payment_type] NVARCHAR(200) NULL,
    [days_for_shipping_real] NVARCHAR(200) NULL,
    [days_for_shipment_scheduled] NVARCHAR(200) NULL,
    [delivery_status] NVARCHAR(200) NULL,
    [late_delivery_risk] NVARCHAR(200) NULL,
    [category_id] NVARCHAR(200) NULL,
    [category_name] NVARCHAR(200) NULL,
    [customer_city] NVARCHAR(200) NULL,
    [customer_country] NVARCHAR(200) NULL,
    [customer_fname] NVARCHAR(200) NULL,
    [customer_id] NVARCHAR(200) NULL,
    [customer_lname] NVARCHAR(200) NULL,
    [customer_segment] NVARCHAR(200) NULL,
    [customer_state] NVARCHAR(200) NULL,
    [customer_street] NVARCHAR(200) NULL,
    [customer_zipcode] NVARCHAR(200) NULL,
    [department_id] NVARCHAR(200) NULL,
    [department_name] NVARCHAR(200) NULL,
    [latitude] NVARCHAR(200) NULL,
    [longitude] NVARCHAR(200) NULL,
    [market] NVARCHAR(200) NULL,
    [order_city] NVARCHAR(200) NULL,
    [order_country] NVARCHAR(200) NULL,
    [order_date] NVARCHAR(200) NULL,
    [order_id] NVARCHAR(200) NULL,
    [order_item_discount] NVARCHAR(200) NULL,
    [order_item_discount_rate] NVARCHAR(200) NULL,
    [order_item_id] NVARCHAR(200) NULL,
    [order_item_profit_ratio] NVARCHAR(200) NULL,
    [order_item_quantity] NVARCHAR(200) NULL,
    [sales] NVARCHAR(200) NULL,
    [order_item_total] NVARCHAR(200) NULL,
    [order_profit_per_order] NVARCHAR(200) NULL,
    [order_region] NVARCHAR(200) NULL,
    [order_state] NVARCHAR(200) NULL,
    [order_status] NVARCHAR(200) NULL,
    [product_card_id] NVARCHAR(200) NULL,
    [product_name] NVARCHAR(200) NULL,
    [product_price] NVARCHAR(200) NULL,
    [shipping_date] NVARCHAR(200) NULL,
    [shipping_mode] NVARCHAR(200) NULL,
    [order_year] NVARCHAR(200) NULL,
    [order_month] NVARCHAR(200) NULL,
    [order_month_name] NVARCHAR(200) NULL,
    [order_day_name] NVARCHAR(200) NULL,
    [shipping_delay_days] NVARCHAR(200) NULL
);

CREATE TABLE dbo.stg_logs (
    [timestamp] NVARCHAR(200) NULL,
    [date] NVARCHAR(200) NULL,
    [year] NVARCHAR(200) NULL,
    [month_num] NVARCHAR(200) NULL,
    [month_name] NVARCHAR(200) NULL,
    [day_name] NVARCHAR(200) NULL,
    [hour] NVARCHAR(200) NULL,
    [department] NVARCHAR(200) NULL,
    [category] NVARCHAR(200) NULL,
    [product] NVARCHAR(200) NULL,
    [action] NVARCHAR(200) NULL,
    [ip] NVARCHAR(200) NULL,
    [is_private_ip] NVARCHAR(200) NULL
);

GO

BULK INSERT dbo.stg_dataco
FROM 'C:\SupplyChain_DB\DataCo_cleaned.csv'          -- <== CHANGE THIS PATH
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDQUOTE = '"', FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);

BULK INSERT dbo.stg_logs
FROM 'C:\SupplyChain_DB\tokenized_access_logs_cleaned.csv'   -- <== CHANGE THIS PATH
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDQUOTE = '"', FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
