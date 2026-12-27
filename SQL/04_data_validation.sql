
-- PROJECT: OLIST E-COMMERCE ANALYTICS
-- FILE: 04_DATA_VALIDATION.SQL
-- PURPOSE: Validate imported customer data

USE olist_ecommerce;


-- 1. CHECK TOTAL RECORDS

SELECT COUNT(*) AS total_customers
FROM customers;


-- 2. VIEW SAMPLE RECORDS

SELECT *
FROM customers
LIMIT 10;


-- 3. CHECK CUSTOMER ID UNIQUENESS

SELECT
    COUNT(*) AS total_records,
    COUNT(customer_id) AS non_null_ids,
    COUNT(DISTINCT customer_id) AS unique_ids
FROM customers;


-- 4. CHECK MISSING VALUES

SELECT
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(customer_unique_id IS NULL) AS missing_unique_id,
    SUM(customer_zip_code_prefix IS NULL) AS missing_zip,
    SUM(customer_city IS NULL) AS missing_city,
    SUM(customer_state IS NULL) AS missing_state
FROM customers;
#____________________________________________________________________________________

-- ==========================================
-- 5. ORDERS DATA VALIDATION
-- ==========================================

-- A. CHECK TOTAL ORDERS

SELECT COUNT(*) AS total_orders
FROM orders;


-- B. CHECK ORDER STATUS DISTRIBUTION

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- C. CHECK MISSING TIMESTAMPS

SELECT
    COUNT(*) AS total_orders,

    SUM(order_purchase_timestamp IS NULL)
        AS missing_purchase_dates,

    SUM(order_approved_at IS NULL)
        AS missing_approval_dates,

    SUM(order_delivered_carrier_date IS NULL)
        AS missing_carrier_dates,

    SUM(order_delivered_customer_date IS NULL)
        AS missing_delivery_dates,

    SUM(order_estimated_delivery_date IS NULL)
        AS missing_estimated_dates

FROM orders;

#++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++


-- 6. INVESTIGATE MISSING DATES BY ORDER STATUS

SELECT
    order_status,

    COUNT(*) AS total_orders,

    SUM(order_approved_at IS NULL)
        AS missing_approval,

    SUM(order_delivered_carrier_date IS NULL)
        AS missing_carrier,

    SUM(order_delivered_customer_date IS NULL)
        AS missing_delivery

FROM orders

GROUP BY order_status

ORDER BY total_orders DESC;

#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
-- 7. INVESTIGATE DELIVERED ORDERS WITH MISSING DATES

SELECT
    order_id,
    order_status,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date

FROM orders

WHERE order_status = 'delivered'

AND (
    order_approved_at IS NULL
    OR order_delivered_carrier_date IS NULL
    OR order_delivered_customer_date IS NULL
);


-- ==========================================
-- 8. ORDER ITEMS DATA VALIDATION
-- ==========================================

-- A. TOTAL RECORDS

SELECT COUNT(*) AS total_order_items
FROM order_items;


-- B. CHECK DUPLICATE ORDER ITEMS

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS duplicate_count
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;


-- C. CHECK MISSING VALUES

SELECT
    COUNT(*) AS total_records,

    SUM(order_id IS NULL) AS missing_order_id,
    SUM(order_item_id IS NULL) AS missing_item_id,
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(seller_id IS NULL) AS missing_seller_id,
    SUM(shipping_limit_date IS NULL) AS missing_shipping_date,
    SUM(price IS NULL) AS missing_price,
    SUM(freight_value IS NULL) AS missing_freight

FROM order_items;


-- D. CHECK PRICE AND FREIGHT RANGES

SELECT
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    AVG(price) AS average_price,

    MIN(freight_value) AS minimum_freight,
    MAX(freight_value) AS maximum_freight,
    AVG(freight_value) AS average_freight

FROM order_items;

#++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

SELECT
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM products
WHERE product_id IN (
    'a21db7596e9fa3a147b6aa6c7c57c60c',
    '1e9e02777a02de03c17eb432be7daf71'
);

#++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

SELECT
    COUNT(*) AS total_products,
    SUM(product_category_name IS NULL) AS missing_category,
    SUM(product_name_lenght IS NULL) AS missing_name_length,
    SUM(product_description_lenght IS NULL) AS missing_description_length,
    SUM(product_photos_qty IS NULL) AS missing_photos_qty,
    SUM(product_weight_g IS NULL) AS missing_weight,
    SUM(product_length_cm IS NULL) AS missing_length,
    SUM(product_height_cm IS NULL) AS missing_height,
    SUM(product_width_cm IS NULL) AS missing_width
FROM products;

#++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

SELECT
    product_id,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM products
WHERE product_weight_g IS NULL
   OR product_length_cm IS NULL
   OR product_height_cm IS NULL;
   

#++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
UPDATE products
SET
    product_weight_g = NULL,
    product_length_cm = NULL,
    product_height_cm = NULL,
    product_width_cm = NULL
WHERE product_id IN (
    '09ff539a621711667c43eba6a3bd8466',
    '5eb564652db742ff8f28759cd8d2652a'
);


#++++++++++++++++++++++++++++++++++++++++++++++++++++++++++


SELECT
    product_id,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM products
WHERE product_id IN (
    '09ff539a621711667c43eba6a3bd8466',
    '5eb564652db742ff8f28759cd8d2652a'
);




USE olist_ecommerce;

SELECT 'customers' AS table_name, COUNT(*) AS total_records
FROM customers

UNION ALL

SELECT 'orders', COUNT(*)
FROM orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM order_items

UNION ALL

SELECT 'products', COUNT(*)
FROM products;




SELECT 'customers' AS table_name, COUNT(*) - COUNT(DISTINCT customer_id) AS duplicate_ids
FROM customers

UNION ALL

SELECT 'orders', COUNT(*) - COUNT(DISTINCT order_id)
FROM orders

UNION ALL

SELECT 'order_items',
       COUNT(*) - COUNT(DISTINCT CONCAT(order_id, '-', order_item_id))
FROM order_items

UNION ALL

SELECT 'products', COUNT(*) - COUNT(DISTINCT product_id)
FROM products;




SELECT
    'Orders without customer' AS check_name,
    COUNT(*) AS problem_records
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'Order items without order',
    COUNT(*)
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Order items without product',
    COUNT(*)
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;




SELECT
    COUNT(*) AS total_records,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(order_item_id IS NULL) AS missing_item_id,
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(seller_id IS NULL) AS missing_seller_id,
    SUM(shipping_limit_date IS NULL) AS missing_shipping_date,
    SUM(price IS NULL) AS missing_price,
    SUM(freight_value IS NULL) AS missing_freight
FROM order_items;




SELECT
    COUNT(*) AS total_products,
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(product_weight_g = 0) AS zero_weight,
    SUM(product_width_cm = 0) AS zero_width,
    SUM(product_weight_g IS NULL) AS missing_weight,
    SUM(product_length_cm IS NULL) AS missing_length,
    SUM(product_height_cm IS NULL) AS missing_height,
    SUM(product_width_cm IS NULL) AS missing_width
FROM products;




SELECT
    product_id,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM products
WHERE product_weight_g = 0;




SELECT
    COUNT(*) AS total_sellers,
    COUNT(DISTINCT seller_id) AS unique_sellers,
    SUM(seller_id IS NULL) AS missing_seller_id,
    SUM(seller_zip_code_prefix IS NULL) AS missing_zip,
    SUM(seller_city IS NULL) AS missing_city,
    SUM(seller_state IS NULL) AS missing_state
FROM sellers;





SELECT
    COUNT(*) AS total_payments,
    COUNT(DISTINCT CONCAT(order_id, '-', payment_sequential))
        AS unique_payment_records,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(payment_sequential IS NULL) AS missing_sequence,
    SUM(payment_type IS NULL) AS missing_payment_type,
    SUM(payment_installments IS NULL) AS missing_installments,
    SUM(payment_value IS NULL) AS missing_payment_value
FROM payments;




SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT review_row_id) AS unique_row_ids,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    SUM(review_id IS NULL) AS missing_review_id,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(review_score IS NULL) AS missing_score,
    SUM(review_creation_date IS NULL) AS missing_creation_date,
    SUM(review_answer_timestamp IS NULL) AS missing_answer_timestamp
FROM reviews;




SELECT
    review_id,
    COUNT(*) AS occurrences
FROM reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;




SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id) AS distinct_review_ids,
    COUNT(DISTINCT order_id) AS distinct_order_ids,
    COUNT(DISTINCT review_row_id) AS distinct_row_ids
FROM reviews;




SELECT
    review_id,
    order_id,
    review_score,
    review_creation_date,
    review_answer_timestamp
FROM reviews
WHERE review_id IN (
    'c444278834184f72b1484dfe47de7f97',
    '308316408775d1600dad81bd3184556d'
)
ORDER BY review_id;




USE olist_ecommerce;

SHOW CREATE TABLE reviews;




USE olist_ecommerce;

SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT review_row_id) AS unique_row_ids,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(DISTINCT order_id) AS unique_order_ids,
    SUM(review_id IS NULL) AS missing_review_id,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(review_score IS NULL) AS missing_score,
    SUM(review_creation_date IS NULL) AS missing_creation_date,
    SUM(review_answer_timestamp IS NULL) AS missing_answer_timestamp
FROM reviews;




-- ==========================================
-- GEOLOCATION DATA VALIDATION
-- ==========================================

USE olist_ecommerce;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT geolocation_row_id) AS unique_row_ids,

    SUM(geolocation_zip_code_prefix IS NULL) AS missing_zip_codes,
    SUM(geolocation_lat IS NULL) AS missing_latitudes,
    SUM(geolocation_lng IS NULL) AS missing_longitudes,
    SUM(geolocation_city IS NULL) AS missing_cities,
    SUM(geolocation_state IS NULL) AS missing_states,

    MIN(geolocation_lat) AS minimum_latitude,
    MAX(geolocation_lat) AS maximum_latitude,
    MIN(geolocation_lng) AS minimum_longitude,
    MAX(geolocation_lng) AS maximum_longitude

FROM geolocation;




SELECT
    COUNT(*) AS total_outside_brazil
FROM geolocation
WHERE
    geolocation_lat NOT BETWEEN -35 AND 6
    OR geolocation_lng NOT BETWEEN -76 AND -32;




SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
FROM geolocation
WHERE
    geolocation_lat NOT BETWEEN -35 AND 6
    OR geolocation_lng NOT BETWEEN -76 AND -32
ORDER BY geolocation_lat;




SELECT
    geolocation_state,
    COUNT(*) AS suspicious_records
FROM geolocation
WHERE
    geolocation_lat NOT BETWEEN -35 AND 6
    OR geolocation_lng NOT BETWEEN -76 AND -32
GROUP BY geolocation_state
ORDER BY suspicious_records DESC;




-- ==========================================
-- GEOLOCATION ZIP CODE DUPLICATE ANALYSIS
-- ==========================================
USE olist_ecommerce;

SELECT
    COUNT(*) AS total_zip_prefix_groups,
    SUM(record_count > 1) AS zip_prefixes_with_multiple_records,
    MAX(record_count) AS maximum_records_for_one_zip
FROM
(
    SELECT
        geolocation_zip_code_prefix,
        COUNT(*) AS record_count
    FROM geolocation
    GROUP BY geolocation_zip_code_prefix
) AS zip_groups;




USE olist_ecommerce;

SELECT 'customers' AS table_name, COUNT(*) AS total_records FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;



USE olist_ecommerce;

SELECT 'customers' AS table_name, COUNT(*) AS total_records FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;




-- ==========================================
-- TOP REPEATED GEOLOCATION ZIP PREFIXES
-- ==========================================

SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS record_count,
    COUNT(DISTINCT geolocation_city) AS distinct_cities,
    COUNT(DISTINCT geolocation_state) AS distinct_states
FROM geolocation
GROUP BY geolocation_zip_code_prefix
ORDER BY record_count DESC
LIMIT 10;



USE olist_ecommerce;

SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS total_records,
    COUNT(DISTINCT geolocation_city) AS distinct_cities,
    COUNT(DISTINCT geolocation_state) AS distinct_states
FROM geolocation
GROUP BY geolocation_zip_code_prefix
HAVING
    COUNT(DISTINCT geolocation_city) > 1
    OR COUNT(DISTINCT geolocation_state) > 1
ORDER BY total_records DESC;




-- ==========================================
-- ZIP PREFIXES ASSOCIATED WITH MULTIPLE STATES
-- ==========================================

USE olist_ecommerce;

SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS record_count,
    COUNT(DISTINCT geolocation_city) AS distinct_cities,
    COUNT(DISTINCT geolocation_state) AS distinct_states,
    GROUP_CONCAT(
        DISTINCT geolocation_state
        ORDER BY geolocation_state
    ) AS associated_states
FROM geolocation
GROUP BY geolocation_zip_code_prefix
HAVING COUNT(DISTINCT geolocation_state) > 1
ORDER BY distinct_states DESC, record_count DESC;



-- ==========================================
-- ZIP PREFIXES ASSOCIATED WITH MULTIPLE STATES
-- ==========================================

USE olist_ecommerce;

SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS record_count,
    COUNT(DISTINCT geolocation_city) AS distinct_cities,
    COUNT(DISTINCT geolocation_state) AS distinct_states,
    GROUP_CONCAT(
        DISTINCT geolocation_state
        ORDER BY geolocation_state
    ) AS associated_states
FROM geolocation
GROUP BY geolocation_zip_code_prefix
HAVING COUNT(DISTINCT geolocation_state) > 1
ORDER BY distinct_states DESC, record_count DESC;




-- ==========================================
-- INSPECT ZIP PREFIXES WITH MULTIPLE STATES
-- ==========================================

USE olist_ecommerce;

SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
FROM geolocation
WHERE geolocation_zip_code_prefix IN (
    79750,
    4011,
    21550,
    80630,
    78557,
    23056,
    72915,
    2116
)
ORDER BY
    geolocation_zip_code_prefix,
    geolocation_state,
    geolocation_city;
    
    
    
    
-- ==========================================
-- INSPECT ZIP PREFIXES MAPPED TO MULTIPLE STATES
-- ==========================================

USE olist_ecommerce;

SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
FROM geolocation
WHERE geolocation_zip_code_prefix IN
(
    79750,
    4011,
    21550,
    80630,
    78557,
    23056,
    72915,
    2116
)
ORDER BY
    geolocation_zip_code_prefix,
    geolocation_state,
    geolocation_city;
    
    
    
    
USE olist_ecommerce;

SELECT
    COUNT(*) AS total_records,
    SUM(geolocation_zip_code_prefix IS NULL) AS missing_zip_prefix,
    SUM(geolocation_lat IS NULL) AS missing_latitude,
    SUM(geolocation_lng IS NULL) AS missing_longitude,
    SUM(geolocation_city IS NULL) AS missing_city,
    SUM(geolocation_state IS NULL) AS missing_state
FROM geolocation;




USE olist_ecommerce;

SELECT
    COUNT(*) AS total_records,
    SUM(geolocation_lat < -90 OR geolocation_lat > 90)
        AS invalid_latitudes,
    SUM(geolocation_lng < -180 OR geolocation_lng > 180)
        AS invalid_longitudes
FROM geolocation;




USE olist_ecommerce;

SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state,
    COUNT(*) AS duplicate_count
FROM geolocation
GROUP BY
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
LIMIT 20;




USE olist_ecommerce;

SELECT
    SUM(record_count) AS records_in_duplicate_groups,
    COUNT(*) AS number_of_duplicate_groups,
    SUM(record_count - 1) AS excess_duplicate_records
FROM
(
    SELECT COUNT(*) AS record_count
    FROM geolocation
    GROUP BY
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    HAVING COUNT(*) > 1
) AS duplicate_groups;



-- ==========================================
-- CATEGORY TRANSLATION DATA VALIDATION
-- ==========================================

USE olist_ecommerce;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT product_category_name) AS unique_portuguese_categories,
    COUNT(DISTINCT product_category_name_english) AS unique_english_categories,
    SUM(product_category_name IS NULL) AS missing_portuguese_categories,
    SUM(product_category_name_english IS NULL) AS missing_english_categories
FROM category_translation;




USE olist_ecommerce;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT product_category_name) AS unique_portuguese_categories,
    COUNT(DISTINCT product_category_name_english) AS unique_english_categories,
    SUM(product_category_name IS NULL) AS missing_portuguese_categories,
    SUM(product_category_name_english IS NULL) AS missing_english_categories
FROM category_translation;




SELECT
    SUM(TRIM(product_category_name) = '') AS blank_portuguese_names,
    SUM(TRIM(product_category_name_english) = '') AS blank_english_names
FROM category_translation;



SELECT
    product_category_name,
    COUNT(*) AS occurrences
FROM category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;



SELECT
    product_category_name_english,
    COUNT(*) AS occurrences
FROM category_translation
GROUP BY product_category_name_english
HAVING COUNT(*) > 1;




-- ==========================================
-- CHECK PRODUCT CATEGORY TRANSLATION COVERAGE
-- ==========================================

SELECT
    COUNT(DISTINCT p.product_category_name) AS total_product_categories,
    COUNT(DISTINCT ct.product_category_name) AS translated_categories,
    COUNT(DISTINCT p.product_category_name)
      - COUNT(DISTINCT ct.product_category_name) AS untranslated_categories
FROM products p
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name;
    
    
    
    
-- ==========================================
-- FIND UNTRANSLATED PRODUCT CATEGORIES
-- ==========================================

SELECT DISTINCT
    p.product_category_name
FROM products p
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE ct.product_category_name IS NULL
ORDER BY p.product_category_name;




USE olist_ecommerce;

SELECT
    CASE
        WHEN p.product_category_name IS NULL THEN 'NULL'
        WHEN TRIM(p.product_category_name) = '' THEN 'EMPTY STRING'
        ELSE p.product_category_name
    END AS untranslated_category,
    COUNT(*) AS product_count
FROM products p
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE ct.product_category_name IS NULL
GROUP BY p.product_category_name
ORDER BY product_count DESC;




SELECT
    COUNT(*) AS blank_category_products,
    SUM(product_category_name IS NULL) AS null_categories,
    SUM(product_category_name = '') AS empty_categories,
    SUM(TRIM(product_category_name) = '') AS whitespace_categories
FROM products;




SELECT
    product_id,
    product_category_name
FROM products
WHERE product_category_name IN (
    'portateis_cozinha_e_preparadores_de_alimentos',
    'pc_gamer'
)
ORDER BY product_category_name;




-- ==========================================
-- FINAL DATABASE VALIDATION
-- ==========================================

USE olist_ecommerce;

SELECT 'customers' AS table_name, COUNT(*) AS total_records FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;




USE olist_ecommerce;

SELECT *
FROM sellers
LIMIT 10;




SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT seller_id) AS unique_sellers,
    SUM(seller_id IS NULL) AS missing_seller_ids
FROM sellers;




SELECT *
FROM category_translation
LIMIT 15;




SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT product_category_name) AS unique_portuguese,
    COUNT(DISTINCT product_category_name_english) AS unique_english
FROM category_translation;

