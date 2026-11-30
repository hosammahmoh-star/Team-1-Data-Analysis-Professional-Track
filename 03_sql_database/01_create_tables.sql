/* ==========================================================================
   3. TABLES: 4 dimensions, 2 order facts, 1 web log table
   ========================================================================== */
USE SupplyChain_DB;
GO

CREATE TABLE dbo.dim_department (
    department_id   INT           NOT NULL,
    department_name NVARCHAR(50)  NOT NULL,
    CONSTRAINT PK_dim_department PRIMARY KEY (department_id),
    CONSTRAINT UQ_dim_department_name UNIQUE (department_name)
);
GO

CREATE TABLE dbo.dim_category (
    category_id     INT           NOT NULL,
    category_name   NVARCHAR(50)  NOT NULL,
    department_id   INT           NOT NULL,
    CONSTRAINT PK_dim_category PRIMARY KEY (category_id),
    CONSTRAINT FK_dim_category_department
        FOREIGN KEY (department_id) REFERENCES dbo.dim_department (department_id)
);
GO

CREATE TABLE dbo.dim_product (
    product_card_id INT            NOT NULL,
    product_name    NVARCHAR(100)  NOT NULL,
    product_price   DECIMAL(10,2)  NOT NULL,
    category_id     INT            NOT NULL,
    CONSTRAINT PK_dim_product PRIMARY KEY (product_card_id),
    CONSTRAINT FK_dim_product_category
        FOREIGN KEY (category_id) REFERENCES dbo.dim_category (category_id)
);
GO

CREATE TABLE dbo.dim_customer (
    customer_id      INT            NOT NULL,
    customer_fname   NVARCHAR(50)   NULL,
    customer_lname   NVARCHAR(50)   NULL,
    customer_segment NVARCHAR(30)   NULL,
    customer_city    NVARCHAR(60)   NULL,
    customer_state   NVARCHAR(10)   NULL,
    customer_country NVARCHAR(50)   NULL,
    customer_street  NVARCHAR(100)  NULL,
    customer_zipcode VARCHAR(10)    NULL,
    latitude         DECIMAL(10,6)  NULL,
    longitude        DECIMAL(10,6)  NULL,
    CONSTRAINT PK_dim_customer PRIMARY KEY (customer_id)
);
GO

CREATE TABLE dbo.fact_orders (
    order_id                    INT           NOT NULL,
    order_date                  DATETIME2(0)  NOT NULL,
    shipping_date               DATETIME2(0)  NULL,
    customer_id                 INT           NOT NULL,
    payment_type                NVARCHAR(20)  NULL,
    order_status                NVARCHAR(30)  NULL,
    delivery_status             NVARCHAR(30)  NULL,
    late_delivery_risk          BIT           NULL,
    shipping_mode               NVARCHAR(30)  NULL,
    days_for_shipping_real      INT           NULL,
    days_for_shipment_scheduled INT           NULL,
    shipping_delay_days         INT           NULL,
    market                      NVARCHAR(30)  NULL,
    order_region                NVARCHAR(50)  NULL,
    order_country               NVARCHAR(60)  NULL,
    order_state                 NVARCHAR(80)  NULL,
    order_city                  NVARCHAR(80)  NULL,
    CONSTRAINT PK_fact_orders PRIMARY KEY (order_id),
    CONSTRAINT FK_fact_orders_customer
        FOREIGN KEY (customer_id) REFERENCES dbo.dim_customer (customer_id)
);
GO

CREATE TABLE dbo.fact_order_items (
    order_item_id       INT            NOT NULL,
    order_id            INT            NOT NULL,
    product_card_id     INT            NOT NULL,
    quantity            INT            NOT NULL,
    sales               DECIMAL(12,2)  NOT NULL,
    discount            DECIMAL(12,2)  NULL,
    discount_rate       DECIMAL(6,4)   NULL,
    item_total          DECIMAL(12,2)  NULL,
    profit              DECIMAL(12,2)  NULL,
    profit_ratio        DECIMAL(8,4)   NULL,
    CONSTRAINT PK_fact_order_items PRIMARY KEY (order_item_id),
    CONSTRAINT FK_items_order
        FOREIGN KEY (order_id) REFERENCES dbo.fact_orders (order_id),
    CONSTRAINT FK_items_product
        FOREIGN KEY (product_card_id) REFERENCES dbo.dim_product (product_card_id)
);
GO

CREATE TABLE dbo.web_logs (
    log_id          INT IDENTITY(1,1) NOT NULL,
    log_timestamp   DATETIME2(0)  NOT NULL,
    log_date        DATE          NOT NULL,
    department_id   INT           NULL,
    category_id     INT           NULL,
    product_card_id INT           NULL,
    product_name    NVARCHAR(100) NOT NULL,
    action          VARCHAR(20)   NOT NULL,
    ip_address      VARCHAR(45)   NULL,
    is_private_ip   BIT           NULL,
    CONSTRAINT PK_web_logs PRIMARY KEY (log_id),
    CONSTRAINT FK_web_logs_department
        FOREIGN KEY (department_id)   REFERENCES dbo.dim_department (department_id),
    CONSTRAINT FK_web_logs_category
        FOREIGN KEY (category_id)     REFERENCES dbo.dim_category (category_id),
    CONSTRAINT FK_web_logs_product
        FOREIGN KEY (product_card_id) REFERENCES dbo.dim_product (product_card_id)
);
GO
