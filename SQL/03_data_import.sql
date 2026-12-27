-- CHECK LOCAL BULK IMPORT SETTINGS

SHOW VARIABLES LIKE 'local_infile';

SHOW VARIABLES LIKE 'secure_file_priv';



-- ==========================================
-- ORDERS CSV IMPORT - CORRECTED DATE FORMAT
-- ==========================================

USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'YOUR_PROJECT_FOLDER/DATA/raw/olist_orders_dataset.csv'

INTO TABLE orders

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    order_id,
    customer_id,
    order_status,
    @purchase_timestamp,
    @approved_at,
    @carrier_date,
    @delivered_date,
    @estimated_date
)

SET
    order_purchase_timestamp =
        STR_TO_DATE(NULLIF(TRIM(@purchase_timestamp), ''), '%d-%m-%Y %H:%i'),

    order_approved_at =
        STR_TO_DATE(NULLIF(TRIM(@approved_at), ''), '%d-%m-%Y %H:%i'),

    order_delivered_carrier_date =
        STR_TO_DATE(NULLIF(TRIM(@carrier_date), ''), '%d-%m-%Y %H:%i'),

    order_delivered_customer_date =
        STR_TO_DATE(NULLIF(TRIM(@delivered_date), ''), '%d-%m-%Y %H:%i'),

    order_estimated_delivery_date =
        STR_TO_DATE(NULLIF(TRIM(@estimated_date), ''), '%d-%m-%Y %H:%i');
        
-- CHECK ORDER DATE CONVERSION

SELECT
    order_id,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM orders
LIMIT 10;        
        

-- ==========================================
-- ORDER ITEMS CSV IMPORT
-- ==========================================

USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'YOUR_PROJECT_FOLDER/DATA/raw/olist_order_items_dataset.csv'

INTO TABLE order_items

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    order_id,
    order_item_id,
    product_id,
    seller_id,
    @shipping_limit_date,
    price,
    freight_value
)

SET
    shipping_limit_date =
        STR_TO_DATE(
            NULLIF(TRIM(@shipping_limit_date), ''),
            '%d-%m-%Y %H:%i:%s'
        );



-- ==========================================
-- PRODUCTS CSV IMPORT - FINAL VERSION
-- ==========================================

USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'YOUR_PROJECT_FOLDER/DATA/raw/olist_products_dataset.csv'

INTO TABLE products

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    product_id,
    product_category_name,
    @name_length,
    @description_length,
    @photos_qty,
    @weight,
    @length,
    @height,
    @width
)

SET
    product_name_lenght =
        NULLIF(TRIM(@name_length), ''),

    product_description_lenght =
        NULLIF(TRIM(@description_length), ''),

    product_photos_qty =
        NULLIF(TRIM(@photos_qty), ''),

    product_weight_g =
        NULLIF(TRIM(@weight), ''),

    product_length_cm =
        NULLIF(TRIM(@length), ''),

    product_height_cm =
        NULLIF(TRIM(@height), ''),

    product_width_cm =
    NULLIF(TRIM(REPLACE(@width, CHAR(13), '')), '');
    
    
    
    
-- ==========================================
-- SELLERS CSV IMPORT
-- ==========================================

USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'YOUR_PROJECT_FOLDER/DATA/raw/olist_sellers_dataset.csv'

INTO TABLE sellers

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
);





-- ==========================================
-- PAYMENTS CSV IMPORT
-- ==========================================

USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'YOUR_PROJECT_FOLDER/DATA/raw/olist_order_payments_dataset.csv'

INTO TABLE payments

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
);





-- ==========================================
-- REVIEWS CSV IMPORT
-- ==========================================

USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'YOUR_PROJECT_FOLDER/DATA/raw/olist_order_reviews_dataset.csv'

INTO TABLE reviews

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    @review_id,
    @order_id,
    @review_score,
    @review_comment_title,
    @review_comment_message,
    @review_creation_date,
    @review_answer_timestamp
)

SET
    review_id = NULLIF(TRIM(@review_id), ''),
    order_id = NULLIF(TRIM(@order_id), ''),
    review_score = NULLIF(TRIM(@review_score), ''),
    review_comment_title =
        NULLIF(TRIM(REPLACE(@review_comment_title, CHAR(13), '')), ''),
    review_comment_message =
        NULLIF(TRIM(REPLACE(@review_comment_message, CHAR(13), '')), ''),
    review_creation_date =
        STR_TO_DATE(
            NULLIF(TRIM(REPLACE(@review_creation_date, CHAR(13), '')), ''),
            '%d-%m-%Y %H:%i'
        ),
    review_answer_timestamp =
        STR_TO_DATE(
            NULLIF(TRIM(REPLACE(@review_answer_timestamp, CHAR(13), '')), ''),
            '%d-%m-%Y %H:%i'
        );
        
        
        
        

-- ==========================================
-- GEOLOCATION CSV IMPORT
-- ==========================================

USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'YOUR_PROJECT_FOLDER/DATA/raw/olist_geolocation_dataset.csv'

INTO TABLE geolocation

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    @geolocation_zip_code_prefix,
    @geolocation_lat,
    @geolocation_lng,
    @geolocation_city,
    @geolocation_state
)

SET
    geolocation_zip_code_prefix =
        NULLIF(TRIM(@geolocation_zip_code_prefix), ''),
    geolocation_lat =
        NULLIF(TRIM(@geolocation_lat), ''),
    geolocation_lng =
        NULLIF(TRIM(@geolocation_lng), ''),
    geolocation_city =
        NULLIF(TRIM(REPLACE(@geolocation_city, CHAR(13), '')), ''),
    geolocation_state =
        NULLIF(TRIM(REPLACE(@geolocation_state, CHAR(13), '')), '');






-- ==========================================
-- CATEGORY TRANSLATION CSV IMPORT
-- ==========================================

USE olist_ecommerce;

LOAD DATA LOCAL INFILE
'YOUR_PROJECT_FOLDER/DATA/raw/product_category_name_translation.csv'

INTO TABLE category_translation

CHARACTER SET utf8mb4

FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'

LINES TERMINATED BY '\n'

IGNORE 1 ROWS

(
    product_category_name,
    product_category_name_english
);




