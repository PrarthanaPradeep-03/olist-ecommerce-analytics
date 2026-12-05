USE Olist_DB;

-- PART 1: remove old tables so we start clean
DROP TABLE IF EXISTS dbo.order_reviews;
DROP TABLE IF EXISTS dbo.order_payments;
DROP TABLE IF EXISTS dbo.order_items;
DROP TABLE IF EXISTS dbo.orders;
DROP TABLE IF EXISTS dbo.products;
DROP TABLE IF EXISTS dbo.product_category_translation;
DROP TABLE IF EXISTS dbo.sellers;
DROP TABLE IF EXISTS dbo.customers;
DROP TABLE IF EXISTS dbo.geolocation;

-- PART 2: create the 9 tables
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
    review_id                CHAR(32)     NOT NULL,
    order_id                 CHAR(32)     NOT NULL CONSTRAINT PK_order_reviews PRIMARY KEY,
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

-- PART 3: load the data from the CSV files
BULK INSERT dbo.customers FROM 'C:\Users\prart\OneDrive\Desktop\Olist_Ecommerce_Analytics\SQL\customers_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.sellers FROM 'C:\Users\prart\OneDrive\Desktop\Olist_Ecommerce_Analytics\SQL\sellers_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.geolocation FROM 'C:\Users\prart\OneDrive\Desktop\Olist_Ecommerce_Analytics\SQL\geolocation_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.product_category_translation FROM 'C:\Users\prart\OneDrive\Desktop\Olist_Ecommerce_Analytics\SQL\category_translation_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.products FROM 'C:\Users\prart\OneDrive\Desktop\Olist_Ecommerce_Analytics\SQL\products_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.orders FROM 'C:\Users\prart\OneDrive\Desktop\Olist_Ecommerce_Analytics\SQL\orders_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.order_items FROM 'C:\Users\prart\OneDrive\Desktop\Olist_Ecommerce_Analytics\SQL\order_items_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.order_payments FROM 'C:\Users\prart\OneDrive\Desktop\Olist_Ecommerce_Analytics\SQL\order_payments_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

BULK INSERT dbo.order_reviews FROM 'C:\Users\prart\OneDrive\Desktop\Olist_Ecommerce_Analytics\SQL\order_reviews_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', CODEPAGE = '65001', KEEPNULLS, TABLOCK);

-- PART 4: count the rows to check everything loaded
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





USE Olist_DB;

-- Check 1: items that point to a missing order, product or seller (expect 0, 0, 0)
SELECT
  (SELECT COUNT(*) FROM dbo.order_items oi LEFT JOIN dbo.orders   o ON o.order_id   = oi.order_id   WHERE o.order_id   IS NULL) AS items_without_order,
  (SELECT COUNT(*) FROM dbo.order_items oi LEFT JOIN dbo.products p ON p.product_id = oi.product_id WHERE p.product_id IS NULL) AS items_without_product,
  (SELECT COUNT(*) FROM dbo.order_items oi LEFT JOIN dbo.sellers  s ON s.seller_id  = oi.seller_id  WHERE s.seller_id  IS NULL) AS items_without_seller;

-- Check 2: repeated orders or customers (expect 0, 0)
SELECT
  (SELECT COUNT(*) - COUNT(DISTINCT order_id)    FROM dbo.orders)    AS duplicate_orders,
  (SELECT COUNT(*) - COUNT(DISTINCT customer_id) FROM dbo.customers) AS duplicate_customers;

-- Check 3: orders that have no items (expect 775)
SELECT COUNT(*) AS orders_without_items
FROM dbo.orders o
WHERE NOT EXISTS (SELECT 1 FROM dbo.order_items oi WHERE oi.order_id = o.order_id);

-- Check 4: delivered before it was bought, which is impossible (expect 0)
SELECT COUNT(*) AS delivered_before_purchase
FROM dbo.orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

-- Check 5: orders marked delivered but with no delivery date (expect 8)
SELECT COUNT(*) AS delivered_without_date
FROM dbo.orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NULL;

-- Check 6: prices that are zero or negative (expect 0)
SELECT COUNT(*) AS bad_prices FROM dbo.order_items WHERE price <= 0;




USE Olist_DB;
GO

CREATE OR ALTER VIEW dbo.vw_order_summary AS
WITH items AS (
    SELECT order_id,
           COUNT(*)           AS items_count,
           SUM(price)         AS item_revenue,
           SUM(freight_value) AS freight_total
    FROM dbo.order_items
    GROUP BY order_id
),
pay AS (
    SELECT order_id,
           SUM(payment_value)             AS payment_total,
           MAX(payment_installments)      AS max_installments,
           COUNT(DISTINCT payment_type)   AS payment_types_used
    FROM dbo.order_payments
    GROUP BY order_id
),
main_pay AS (
    SELECT order_id, payment_type
    FROM (
        SELECT order_id, payment_type,
               ROW_NUMBER() OVER (PARTITION BY order_id
                                  ORDER BY payment_value DESC, payment_sequential) AS rn
        FROM dbo.order_payments
    ) AS ranked
    WHERE rn = 1
)
SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_state,
    c.customer_city,
    o.order_status,
    o.order_purchase_timestamp,
    CAST(o.order_purchase_timestamp AS DATE)                        AS purchase_date,
    YEAR(o.order_purchase_timestamp)                                AS order_year,
    MONTH(o.order_purchase_timestamp)                               AS order_month,
    YEAR(o.order_purchase_timestamp) * 100 + MONTH(o.order_purchase_timestamp) AS order_year_month,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    i.items_count,
    i.item_revenue,
    i.freight_total,
    p.payment_total,
    p.max_installments,
    mp.payment_type                                                 AS main_payment_type,
    r.review_score,
    CASE WHEN o.order_delivered_customer_date IS NULL THEN NULL
         ELSE CAST(FLOOR(DATEDIFF(SECOND, o.order_purchase_timestamp, o.order_delivered_customer_date) / 86400.0) AS INT)
    END                                                             AS delivery_days,
    CAST(FLOOR(DATEDIFF(SECOND, o.order_purchase_timestamp, o.order_estimated_delivery_date) / 86400.0) AS INT) AS promised_days,
    CASE WHEN o.order_delivered_customer_date IS NULL THEN NULL
         ELSE DATEDIFF(DAY, CAST(o.order_estimated_delivery_date AS DATE), CAST(o.order_delivered_customer_date AS DATE))
    END                                                             AS delay_days,
    CASE WHEN o.order_delivered_customer_date IS NULL THEN NULL
         WHEN CAST(o.order_delivered_customer_date AS DATE) > CAST(o.order_estimated_delivery_date AS DATE) THEN 1
         ELSE 0
    END                                                             AS is_late
FROM dbo.orders AS o
JOIN dbo.customers AS c       ON c.customer_id = o.customer_id
LEFT JOIN items AS i          ON i.order_id = o.order_id
LEFT JOIN pay AS p            ON p.order_id = o.order_id
LEFT JOIN main_pay AS mp      ON mp.order_id = o.order_id
LEFT JOIN dbo.order_reviews AS r ON r.order_id = o.order_id;
GO

CREATE OR ALTER VIEW dbo.vw_item_details AS
SELECT
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    s.seller_state,
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    oi.price,
    oi.freight_value,
    os.order_status,
    os.purchase_date,
    os.order_year,
    os.order_year_month,
    os.customer_unique_id,
    os.customer_state,
    os.review_score,
    os.is_late,
    os.delivery_days
FROM dbo.order_items AS oi
JOIN dbo.products AS p   ON p.product_id = oi.product_id
LEFT JOIN dbo.product_category_translation AS t ON t.product_category_name = p.product_category_name
JOIN dbo.sellers AS s    ON s.seller_id = oi.seller_id
JOIN dbo.vw_order_summary AS os ON os.order_id = oi.order_id;
GO

CREATE OR ALTER VIEW dbo.vw_dim_state AS
SELECT state_code, state_name, region
FROM (VALUES
    ('AC', 'Acre',                'North'),
    ('AL', 'Alagoas',             'Northeast'),
    ('AM', 'Amazonas',            'North'),
    ('AP', 'Amapa',               'North'),
    ('BA', 'Bahia',               'Northeast'),
    ('CE', 'Ceara',               'Northeast'),
    ('DF', 'Distrito Federal',    'Central-West'),
    ('ES', 'Espirito Santo',      'Southeast'),
    ('GO', 'Goias',               'Central-West'),
    ('MA', 'Maranhao',            'Northeast'),
    ('MG', 'Minas Gerais',        'Southeast'),
    ('MS', 'Mato Grosso do Sul',  'Central-West'),
    ('MT', 'Mato Grosso',         'Central-West'),
    ('PA', 'Para',                'North'),
    ('PB', 'Paraiba',             'Northeast'),
    ('PE', 'Pernambuco',          'Northeast'),
    ('PI', 'Piaui',               'Northeast'),
    ('PR', 'Parana',              'South'),
    ('RJ', 'Rio de Janeiro',      'Southeast'),
    ('RN', 'Rio Grande do Norte', 'Northeast'),
    ('RO', 'Rondonia',            'North'),
    ('RR', 'Roraima',             'North'),
    ('RS', 'Rio Grande do Sul',   'South'),
    ('SC', 'Santa Catarina',      'South'),
    ('SE', 'Sergipe',             'Northeast'),
    ('SP', 'Sao Paulo',           'Southeast'),
    ('TO', 'Tocantins',           'North')
) AS v(state_code, state_name, region);
GO




SELECT COUNT(*) AS view_rows, COUNT(DISTINCT order_id) AS distinct_orders
FROM dbo.vw_order_summary;

SELECT
  (SELECT ROUND(SUM(item_revenue), 2) FROM dbo.vw_order_summary WHERE order_status = 'delivered') AS revenue_from_orders,
  (SELECT ROUND(SUM(price), 2)        FROM dbo.vw_item_details  WHERE order_status = 'delivered') AS revenue_from_items;

SELECT COUNT(*) AS item_rows FROM dbo.vw_item_details;


//monthly sales trend


SELECT order_year_month,
       COUNT(*)                        AS orders,
       ROUND(SUM(item_revenue), 2)     AS revenue,
       ROUND(AVG(item_revenue), 2)     AS avg_order_value
FROM   dbo.vw_order_summary
WHERE  order_status = 'delivered'
  AND  order_year_month BETWEEN 201701 AND 201808
GROUP BY order_year_month
ORDER BY order_year_month;



SELECT TOP 10
       category,
       ROUND(SUM(price), 2)  AS revenue,
       COUNT(*)              AS items_sold,
       ROUND(100.0 * SUM(price) / SUM(SUM(price)) OVER (), 2) AS revenue_share_pct
FROM   dbo.vw_item_details
WHERE  order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC;



SELECT category,
       COUNT(*)                                    AS orders,
       ROUND(AVG(CAST(review_score AS FLOAT)), 2)  AS avg_review
FROM  (SELECT DISTINCT order_id, category, review_score
       FROM   dbo.vw_item_details
       WHERE  order_status = 'delivered') AS oc
GROUP BY category
HAVING COUNT(*) >= 100
   AND AVG(CAST(review_score AS FLOAT)) < 4.0
ORDER BY avg_review;

\\how late delivery hurts reviews

SELECT CASE WHEN delay_days <= 0 THEN ' On time or early'
            WHEN delay_days <= 3 THEN ' 1-3 days late'
            WHEN delay_days <= 7 THEN ' 4-7 days late'
            ELSE                      ' 8+ days late' END AS delay_bucket,
       COUNT(*)                                    AS orders,
       ROUND(AVG(CAST(review_score AS FLOAT)), 2)  AS avg_review
FROM   dbo.vw_order_summary
WHERE  order_status = 'delivered'
  AND  delay_days IS NOT NULL
GROUP BY CASE WHEN delay_days <= 0 THEN ' On time or early'
              WHEN delay_days <= 3 THEN ' 1-3 days late'
              WHEN delay_days <= 7 THEN ' 4-7 days late'
              ELSE                      ' 8+ days late' END
ORDER BY delay_bucket;


Step 18: slowest states for delivery



WITH st AS (
    SELECT customer_state,
           COUNT(*)                                AS orders,
           AVG(delivery_days * 1.0)                AS avg_days,
           100.0 * AVG(CAST(is_late AS FLOAT))     AS late_pct,
           AVG(CAST(review_score AS FLOAT))        AS avg_review
    FROM   dbo.vw_order_summary
    WHERE  order_status = 'delivered' AND delivery_days IS NOT NULL
    GROUP BY customer_state
    HAVING COUNT(*) >= 500
)
SELECT customer_state, orders,
       ROUND(avg_days, 1)   AS avg_delivery_days,
       ROUND(late_pct, 1)   AS late_pct,
       ROUND(avg_review, 2) AS avg_review,
       RANK() OVER (ORDER BY avg_days DESC) AS slowest_rank
FROM   st
ORDER BY slowest_rank;

Step 19: one-time customers versus repeat customers

WITH cust AS (
    SELECT customer_unique_id,
           COUNT(*)           AS orders,
           SUM(item_revenue)  AS revenue
    FROM   dbo.vw_order_summary
    WHERE  order_status = 'delivered'
    GROUP BY customer_unique_id
)
SELECT CASE WHEN orders = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
       COUNT(*)                                               AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)     AS pct_customers,
       ROUND(SUM(revenue), 2)                                 AS revenue,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS pct_revenue
FROM   cust
GROUP BY CASE WHEN orders = 1 THEN 'One-time' ELSE 'Repeat' END
ORDER BY customers DESC;


Step 20: how many sellers earn 80% of the money?


WITH s AS (
    SELECT seller_id, SUM(price) AS revenue
    FROM   dbo.vw_item_details
    WHERE  order_status = 'delivered'
    GROUP BY seller_id
),
c AS (
    SELECT seller_id, revenue,
           SUM(revenue) OVER (ORDER BY revenue DESC, seller_id ROWS UNBOUNDED PRECEDING) AS running_revenue,
           SUM(revenue) OVER ()                                                          AS total_revenue
    FROM   s
)
SELECT COUNT(*)                                   AS sellers_needed_for_80pct,
       (SELECT COUNT(*) FROM s)                   AS total_active_sellers,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM s), 1) AS pct_of_sellers
FROM   c
WHERE  running_revenue - revenue < 0.8 * total_revenue;



 Q01. Most expensive items ever sold
SELECT TOP 10
       order_id, product_id, price, freight_value
FROM   dbo.order_items
ORDER BY price DESC, order_id;

Q02. Worst late deliveries in November 2017
SELECT TOP 10
       order_id, customer_state, delay_days, review_score
FROM   dbo.vw_order_summary
WHERE  order_status = 'delivered'
  AND  is_late = 1
  AND  order_year_month = 201711
ORDER BY delay_days DESC, order_id;


Q03. Heavy products in home-related categories
SELECT TOP 10
       p.product_id,
       t.product_category_name_english AS category,
       p.product_weight_g
FROM   dbo.products AS p
JOIN   dbo.product_category_translation AS t
       ON t.product_category_name = p.product_category_name
WHERE  p.product_weight_g > 20000
  AND (t.product_category_name_english LIKE '%furniture%'
       OR t.product_category_name_english IN ('bed_bath_table', 'housewares'))
ORDER BY p.product_weight_g DESC, p.product_id;


 SECTION 2: AGGREGATES, GROUP BY, HAVING (KPIs)


 Q04. Order status mix
SELECT order_status,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders
FROM   dbo.orders
GROUP BY order_status
ORDER BY orders DESC;


Q07. Revenue by customer state
SELECT TOP 10
       customer_state,
       COUNT(*)                     AS orders,
       ROUND(SUM(item_revenue), 2)  AS revenue,
       ROUND(AVG(item_revenue), 2)  AS avg_order_value
FROM   dbo.vw_order_summary
WHERE  order_status = 'delivered'
GROUP BY customer_state
HAVING COUNT(*) >= 500
ORDER BY revenue DESC;


10. Payment methods
SELECT payment_type,
       COUNT(DISTINCT order_id)                         AS orders,
       ROUND(SUM(payment_value), 2)                     AS total_value,
       ROUND(AVG(CAST(payment_installments AS FLOAT)), 2) AS avg_installments
FROM   dbo.order_payments
GROUP BY payment_type
ORDER BY orders DESC;


Q11. Freight cost by state
SELECT TOP 10
       customer_state,
       COUNT(*)                                          AS orders,
       ROUND(AVG(freight_total), 2)                      AS avg_freight,
       ROUND(100.0 * SUM(freight_total) / SUM(item_revenue), 1) AS freight_pct_of_item_revenue
FROM   dbo.vw_order_summary
WHERE  order_status = 'delivered'
GROUP BY customer_state
HAVING COUNT(*) >= 500
ORDER BY avg_freight DESC;


 SECTION 3: JOINS

 Q12. Orders that have no items (LEFT JOIN anti-join)

SELECT o.order_status,
       COUNT(*) AS orders_without_items
FROM   dbo.orders AS o
LEFT JOIN dbo.order_items AS oi ON oi.order_id = o.order_id
WHERE  oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY orders_without_items DESC;


Q13. Top 10 sellers by revenue (INNER JOIN)

SELECT TOP 10
       s.seller_id, s.seller_city, s.seller_state,
       COUNT(DISTINCT d.order_id)  AS orders,
       ROUND(SUM(d.price), 2)      AS revenue
FROM   dbo.vw_item_details AS d
JOIN   dbo.sellers AS s ON s.seller_id = d.seller_id
WHERE  d.order_status = 'delivered'
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY revenue DESC;

Q14. Low-selling categories (LEFT JOIN chain)

SELECT t.product_category_name_english AS category,
       COUNT(oi.order_id)              AS items_sold
FROM   dbo.product_category_translation AS t
LEFT JOIN dbo.products    AS p  ON p.product_category_name = t.product_category_name
LEFT JOIN dbo.order_items AS oi ON oi.product_id = p.product_id
GROUP BY t.product_category_name_english
HAVING COUNT(oi.order_id) < 50
ORDER BY items_sold, category;

Q15. Revenue and delivery speed by region

SELECT st.region,
       COUNT(*)                          AS orders,
       ROUND(SUM(os.item_revenue), 2)    AS revenue,
       ROUND(AVG(os.delivery_days * 1.0), 1) AS avg_delivery_days
FROM   dbo.vw_order_summary AS os
JOIN   dbo.vw_dim_state     AS st ON st.state_code = os.customer_state
WHERE  os.order_status = 'delivered'
GROUP BY st.region
ORDER BY revenue DESC;

Q16. Late-delivery rate by seller state

SELECT seller_state,
       COUNT(*)                                       AS items,
       ROUND(100.0 * AVG(CAST(is_late AS FLOAT)), 2)  AS late_pct
FROM   dbo.vw_item_details
WHERE  order_status = 'delivered'
GROUP BY seller_state
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC;


 SECTION 4: CASE WHEN


 Q18. Order value bands

SELECT CASE WHEN item_revenue <  50  THEN '1. Under 50'
            WHEN item_revenue < 100  THEN '2. 50 to 99'
            WHEN item_revenue < 200  THEN '3. 100 to 199'
            WHEN item_revenue < 500  THEN '4. 200 to 499'
            ELSE                          '5. 500 and above' END AS value_band,
       COUNT(*)                                                  AS orders,
       ROUND(SUM(item_revenue), 2)                               AS revenue,
       ROUND(100.0 * SUM(item_revenue) / SUM(SUM(item_revenue)) OVER (), 1) AS pct_of_revenue
FROM   dbo.vw_order_summary
WHERE  order_status = 'delivered'
GROUP BY CASE WHEN item_revenue <  50  THEN '1. Under 50'
              WHEN item_revenue < 100  THEN '2. 50 to 99'
              WHEN item_revenue < 200  THEN '3. 100 to 199'
              WHEN item_revenue < 500  THEN '4. 200 to 499'
              ELSE                          '5. 500 and above' END
ORDER BY value_band;

Q19. Negative-review share by category (conditional aggregation)

SELECT TOP 10
       category,
       COUNT(*) AS orders,
       ROUND(100.0 * SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) / COUNT(*), 1) AS negative_pct,
       ROUND(100.0 * SUM(CASE WHEN review_score >= 4 THEN 1 ELSE 0 END) / COUNT(*), 1) AS positive_pct
FROM  (SELECT DISTINCT order_id, category, review_score
       FROM   dbo.vw_item_details
       WHERE  order_status = 'delivered' AND review_score IS NOT NULL) AS oc
GROUP BY category
HAVING COUNT(*) >= 500
ORDER BY negative_pct DESC;

SECTION 5: SUBQUERIES

Q20. Orders above the average order value (scalar subquery)

SELECT COUNT(*) AS orders_above_average,
       ROUND(100.0 * COUNT(*) /
             (SELECT COUNT(*) FROM dbo.vw_order_summary WHERE order_status = 'delivered'), 1) AS pct_of_orders,
       ROUND((SELECT AVG(item_revenue) FROM dbo.vw_order_summary
              WHERE order_status = 'delivered'), 2) AS average_order_value
FROM   dbo.vw_order_summary
WHERE  order_status = 'delivered'
  AND  item_revenue > (SELECT AVG(item_revenue) FROM dbo.vw_order_summary
                       WHERE order_status = 'delivered');



Q21. Big sellers with below-average reviews (subquery in HAVING)

SELECT TOP 10
       seller_id, seller_state,
       COUNT(DISTINCT order_id)                    AS orders,
       ROUND(SUM(price), 2)                        AS revenue,
       ROUND(AVG(CAST(review_score AS FLOAT)), 2)  AS avg_review
FROM   dbo.vw_item_details
WHERE  order_status = 'delivered'
GROUP BY seller_id, seller_state
HAVING COUNT(DISTINCT order_id) >= 100
   AND AVG(CAST(review_score AS FLOAT)) <
       (SELECT AVG(CAST(review_score AS FLOAT))
        FROM dbo.vw_order_summary WHERE order_status = 'delivered')
ORDER BY revenue DESC;


Q22. Categories earning more than the average category (subquery in FROM)

SELECT c.category, ROUND(c.revenue, 2) AS revenue
FROM  (SELECT category, SUM(price) AS revenue
       FROM   dbo.vw_item_details
       WHERE  order_status = 'delivered'
       GROUP BY category) AS c
WHERE c.revenue > (SELECT AVG(x.revenue)
                   FROM  (SELECT SUM(price) AS revenue
                          FROM   dbo.vw_item_details
                          WHERE  order_status = 'delivered'
                          GROUP BY category) AS x)
ORDER BY c.revenue DESC;


Q23. Orders paid with more than one payment type (IN subquery)

SELECT COUNT(*)                       AS split_payment_orders,
       ROUND(AVG(item_revenue), 2)    AS avg_item_revenue
FROM   dbo.vw_order_summary
WHERE  order_status = 'delivered'
  AND  order_id IN (SELECT order_id
                    FROM   dbo.order_payments
                    GROUP BY order_id
                    HAVING COUNT(DISTINCT payment_type) > 1);



Q24. Customers who bought in both 2017 and 2018 (EXISTS)

SELECT COUNT(DISTINCT c.customer_unique_id) AS customers_in_both_years
FROM   dbo.orders AS o
JOIN   dbo.customers AS c ON c.customer_id = o.customer_id
WHERE  o.order_status = 'delivered'
  AND  YEAR(o.order_purchase_timestamp) = 2017
  AND  EXISTS (SELECT 1
               FROM   dbo.orders AS o2
               JOIN   dbo.customers AS c2 ON c2.customer_id = o2.customer_id
               WHERE  c2.customer_unique_id = c.customer_unique_id
                 AND  o2.order_status = 'delivered'
                 AND  YEAR(o2.order_purchase_timestamp) = 2018);




SECTION 6: CTEs (WITH ...)

Q26. Month-over-month revenue growth (CTE + LAG)

WITH m AS (
    SELECT order_year_month AS ym,
           SUM(item_revenue) AS revenue
    FROM   dbo.vw_order_summary
    WHERE  order_status = 'delivered'
      AND  order_year_month BETWEEN 201701 AND 201808
    GROUP BY order_year_month
)
SELECT ym,
       ROUND(revenue, 2) AS revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY ym))
                   / LAG(revenue) OVER (ORDER BY ym), 1) AS mom_growth_pct
FROM   m
ORDER BY ym;


Q27. Seller scorecard (CTE + CASE)

WITH s AS (
    SELECT seller_id,
           COUNT(DISTINCT order_id)                  AS orders,
           SUM(price)                                AS revenue,
           AVG(CAST(review_score AS FLOAT))          AS avg_review,
           100.0 * AVG(CAST(is_late AS FLOAT))       AS late_pct
    FROM   dbo.vw_item_details
    WHERE  order_status = 'delivered'
    GROUP BY seller_id
    HAVING COUNT(DISTINCT order_id) >= 30
)
SELECT CASE WHEN avg_review >= 4.3 AND late_pct <= 8 THEN 'Star'
            WHEN avg_review <  3.8 OR  late_pct > 15 THEN 'At risk'
            ELSE 'Watch' END                 AS seller_tier,
       COUNT(*)                              AS sellers,
       ROUND(SUM(revenue), 2)                AS revenue,
       ROUND(AVG(avg_review), 2)             AS avg_review
FROM   s
GROUP BY CASE WHEN avg_review >= 4.3 AND late_pct <= 8 THEN 'Star'
              WHEN avg_review <  3.8 OR  late_pct > 15 THEN 'At risk'
              ELSE 'Watch' END
ORDER BY sellers DESC;



 SECTION 7: WINDOW FUNCTIONS

 Q29. Top 3 categories in each year (RANK + PARTITION BY)

WITH c AS (
    SELECT order_year, category, SUM(price) AS revenue
    FROM   dbo.vw_item_details
    WHERE  order_status = 'delivered' AND order_year IN (2017, 2018)
    GROUP BY order_year, category
),
r AS (
    SELECT order_year, category, revenue,
           RANK() OVER (PARTITION BY order_year ORDER BY revenue DESC) AS rnk
    FROM   c
)
SELECT order_year, rnk, category, ROUND(revenue, 2) AS revenue
FROM   r
WHERE  rnk <= 3
ORDER BY order_year, rnk;

Q30. Running (cumulative) revenue

WITH m AS (
    SELECT order_year_month AS ym, SUM(item_revenue) AS revenue
    FROM   dbo.vw_order_summary
    WHERE  order_status = 'delivered' AND order_year_month BETWEEN 201701 AND 201808
    GROUP BY order_year_month
)
SELECT ym,
       ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY ym ROWS UNBOUNDED PRECEDING), 2) AS cumulative_revenue
FROM   m
ORDER BY ym;


Q32. Days until a customer''s second order (LAG)

WITH o AS (
    SELECT customer_unique_id,
           order_purchase_timestamp AS ts,
           ROW_NUMBER() OVER (PARTITION BY customer_unique_id
                              ORDER BY order_purchase_timestamp, order_id) AS rn,
           LAG(order_purchase_timestamp) OVER (PARTITION BY customer_unique_id
                              ORDER BY order_purchase_timestamp, order_id) AS prev_ts
    FROM   dbo.vw_order_summary
    WHERE  order_status = 'delivered'
)
SELECT COUNT(*)                                    AS repeat_customers,
       ROUND(AVG(DATEDIFF(DAY, prev_ts, ts) * 1.0), 1) AS avg_days_to_second_order,
       MIN(DATEDIFF(DAY, prev_ts, ts))             AS fastest_days,
       MAX(DATEDIFF(DAY, prev_ts, ts))             AS slowest_days
FROM   o
WHERE  rn = 2;

Q33. Order value quartiles (NTILE)

WITH q AS (
    SELECT item_revenue,
           NTILE(4) OVER (ORDER BY item_revenue) AS quartile
    FROM   dbo.vw_order_summary
    WHERE  order_status = 'delivered'
)
SELECT quartile,
       COUNT(*)                         AS orders,
       ROUND(MIN(item_revenue), 2)      AS min_value,
       ROUND(MAX(item_revenue), 2)      AS max_value,
       ROUND(SUM(item_revenue), 2)      AS revenue,
       ROUND(100.0 * SUM(item_revenue) / SUM(SUM(item_revenue)) OVER (), 1) AS pct_of_revenue
FROM   q
GROUP BY quartile
ORDER BY quartile;


Q34. Best seller in each state (ROW_NUMBER + PARTITION BY)

WITH s AS (
    SELECT seller_state, seller_id, SUM(price) AS revenue
    FROM   dbo.vw_item_details
    WHERE  order_status = 'delivered'
    GROUP BY seller_state, seller_id
),
r AS (
    SELECT seller_state, seller_id, revenue,
           ROW_NUMBER() OVER (PARTITION BY seller_state ORDER BY revenue DESC, seller_id) AS rn
    FROM   s
)
SELECT TOP 10 seller_state, seller_id, ROUND(revenue, 2) AS revenue
FROM   r
WHERE  rn = 1
ORDER BY revenue DESC;
