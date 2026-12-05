IF DB_ID('Olist_DB') IS NULL
    CREATE DATABASE Olist_DB;

	USE Olist_DB;

DROP TABLE IF EXISTS dbo.order_reviews;
DROP TABLE IF EXISTS dbo.order_payments;
DROP TABLE IF EXISTS dbo.order_items;
DROP TABLE IF EXISTS dbo.orders;
DROP TABLE IF EXISTS dbo.products;
DROP TABLE IF EXISTS dbo.product_category_translation;
DROP TABLE IF EXISTS dbo.sellers;
DROP TABLE IF EXISTS dbo.customers;
DROP TABLE IF EXISTS dbo.geolocation;

CREATE TABLE dbo.customers (
    customer_id               CHAR(32)      NOT NULL CONSTRAINT PK_customers PRIMARY KEY,
    customer_unique_id        CHAR(32)      NOT NULL,
    customer_zip_code_prefix  CHAR(5)       NOT NULL,
    customer_city             NVARCHAR(100) NOT NULL,
    customer_state            CHAR(2)       NOT NULL
);

CREATE TABLE dbo.sellers (
    seller_id                 CHAR(32)      NOT NULL CONSTRAINT PK_sellers PRIMARY KEY,
    seller_zip_code_prefix    CHAR(5)       NOT NULL,
    seller_city               NVARCHAR(100) NOT NULL,
    seller_state              CHAR(2)       NOT NULL
);

CREATE TABLE dbo.geolocation (
    geolocation_zip_code_prefix CHAR(5)     NOT NULL CONSTRAINT PK_geolocation PRIMARY KEY,
    geolocation_lat             FLOAT       NOT NULL,
    geolocation_lng             FLOAT       NOT NULL,
    geolocation_state           CHAR(2)     NOT NULL
);

CREATE TABLE dbo.product_category_translation (
    product_category_name          VARCHAR(100) NOT NULL CONSTRAINT PK_category_translation PRIMARY KEY,
    product_category_name_english  VARCHAR(100) NOT NULL
);

CREATE TABLE dbo.products (
    product_id                 CHAR(32)     NOT NULL CONSTRAINT PK_products PRIMARY KEY,
    product_category_name      VARCHAR(100) NULL,
    product_name_length        INT          NULL,
    product_description_length INT          NULL,
    product_photos_qty         INT          NULL,
    product_weight_g           INT          NULL,
    product_length_cm          INT          NULL,
    product_height_cm          INT          NULL,
    product_width_cm           INT          NULL,
    CONSTRAINT FK_products_category FOREIGN KEY (product_category_name)
        REFERENCES dbo.product_category_translation (product_category_name)
);

CREATE TABLE dbo.orders (
    order_id                       CHAR(32)     NOT NULL CONSTRAINT PK_orders PRIMARY KEY,
    customer_id                    CHAR(32)     NOT NULL,
    order_status                   VARCHAR(20)  NOT NULL,
    order_purchase_timestamp       DATETIME2(0) NOT NULL,
    order_approved_at              DATETIME2(0) NULL,
    order_delivered_carrier_date   DATETIME2(0) NULL,
    order_delivered_customer_date  DATETIME2(0) NULL,
    order_estimated_delivery_date  DATETIME2(0) NOT NULL,
    CONSTRAINT FK_orders_customers FOREIGN KEY (customer_id) REFERENCES dbo.customers (customer_id)
);

CREATE TABLE dbo.order_items (
    order_id             CHAR(32)      NOT NULL,
    order_item_id        SMALLINT      NOT NULL,
    product_id           CHAR(32)      NOT NULL,
    seller_id            CHAR(32)      NOT NULL,
    shipping_limit_date  DATETIME2(0)  NOT NULL,
    price                DECIMAL(10,2) NOT NULL,
    freight_value        DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_order_items PRIMARY KEY (order_id, order_item_id),
    CONSTRAINT FK_items_orders   FOREIGN KEY (order_id)   REFERENCES dbo.orders   (order_id),
    CONSTRAINT FK_items_products FOREIGN KEY (product_id) REFERENCES dbo.products (product_id),
    CONSTRAINT FK_items_sellers  FOREIGN KEY (seller_id)  REFERENCES dbo.sellers  (seller_id)
);

CREATE TABLE dbo.order_payments (
    order_id               CHAR(32)      NOT NULL,
    payment_sequential     SMALLINT      NOT NULL,
    payment_type           VARCHAR(20)   NOT NULL,
    payment_installments   SMALLINT      NOT NULL,
    payment_value          DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_order_payments PRIMARY KEY (order_id, payment_sequential),
    CONSTRAINT FK_payments_orders FOREIGN KEY (order_id) REFERENCES dbo.orders (order_id)
);

CREATE TABLE dbo.order_reviews (
    order_id                 CHAR(32)     NOT NULL CONSTRAINT PK_order_reviews PRIMARY KEY,
    review_id                CHAR(32)     NOT NULL,
    review_score             TINYINT      NOT NULL CONSTRAINT CK_review_score CHECK (review_score BETWEEN 1 AND 5),
    review_creation_date     DATETIME2(0) NULL,
    review_answer_timestamp  DATETIME2(0) NULL,
    CONSTRAINT FK_reviews_orders FOREIGN KEY (order_id) REFERENCES dbo.orders (order_id)
);

CREATE INDEX IX_orders_customer   ON dbo.orders (customer_id);
CREATE INDEX IX_orders_purchase   ON dbo.orders (order_purchase_timestamp);
CREATE INDEX IX_items_product     ON dbo.order_items (product_id);
CREATE INDEX IX_items_seller      ON dbo.order_items (seller_id);
CREATE INDEX IX_customers_unique  ON dbo.customers (customer_unique_id);


USE Olist_DB;

BULK INSERT dbo.customers FROM 'C:\OlistData\customers_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.sellers FROM 'C:\OlistData\sellers_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.geolocation FROM 'C:\OlistData\geolocation_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.product_category_translation FROM 'C:\OlistData\category_translation_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.products FROM 'C:\OlistData\products_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.orders FROM 'C:\OlistData\orders_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.order_items FROM 'C:\OlistData\order_items_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.order_payments FROM 'C:\OlistData\order_payments_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.order_reviews FROM 'C:\OlistData\order_reviews_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);






USE Olist_DB;

SELECT table_name, actual_rows, expected_rows,
       CASE WHEN actual_rows = expected_rows THEN 'OK' ELSE 'CHECK THIS' END AS ok
FROM (
    SELECT 'customers' AS table_name, COUNT(*) AS actual_rows, 99441 AS expected_rows FROM dbo.customers
    UNION ALL SELECT 'sellers', COUNT(*), 3095 FROM dbo.sellers
    UNION ALL SELECT 'geolocation', COUNT(*), 19010 FROM dbo.geolocation
    UNION ALL SELECT 'product_category_translation', COUNT(*), 73 FROM dbo.product_category_translation
    UNION ALL SELECT 'products', COUNT(*), 32951 FROM dbo.products
    UNION ALL SELECT 'orders', COUNT(*), 99441 FROM dbo.orders
    UNION ALL SELECT 'order_items', COUNT(*), 112650 FROM dbo.order_items
    UNION ALL SELECT 'order_payments', COUNT(*), 103886 FROM dbo.order_payments
    UNION ALL SELECT 'order_reviews', COUNT(*), 98673 FROM dbo.order_reviews
) AS x;