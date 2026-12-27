-- ==========================================
-- 01. OVERALL BUSINESS PERFORMANCE
-- ==========================================

USE olist_ecommerce;

SELECT
    (SELECT COUNT(*)
     FROM orders) AS total_orders,

    (SELECT COUNT(*)
     FROM orders
     WHERE order_status = 'delivered') AS delivered_orders,

    (SELECT COUNT(*)
     FROM customers) AS total_customers,

    (SELECT COUNT(*)
     FROM sellers) AS total_sellers,

    (SELECT SUM(payment_value)
     FROM payments) AS total_payment_value,

    (SELECT SUM(payment_value) / COUNT(DISTINCT order_id)
     FROM payments) AS average_order_value;
     
     
     
     
-- ==========================================
-- 02. ORDER STATUS DISTRIBUTION
-- ==========================================

SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders),
        2
    ) AS percentage_of_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;



-- ==========================================
-- 03. MONTHLY ORDER TREND
-- ==========================================

SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(*) AS total_orders
FROM orders
WHERE order_purchase_timestamp IS NOT NULL
GROUP BY DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
ORDER BY order_month;




USE olist_ecommerce;

-- CUSTOMER DISTRIBUTION BY STATE

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC;




USE olist_ecommerce;

-- REVENUE BY CUSTOMER STATE

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(p.payment_value), 2) AS total_revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY c.customer_state
ORDER BY total_revenue DESC;



USE olist_ecommerce;

-- AVERAGE ORDER VALUE BY CUSTOMER STATE

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(p.payment_value), 2) AS total_revenue,
    ROUND(
        SUM(p.payment_value) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY c.customer_state
ORDER BY average_order_value DESC;




USE olist_ecommerce;

-- PAYMENT METHOD DISTRIBUTION

SELECT
    payment_type,
    COUNT(*) AS total_payments,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM payments),
        2
    ) AS percentage_of_payments
FROM payments
GROUP BY payment_type
ORDER BY total_payments DESC;




USE olist_ecommerce;

-- CREDIT CARD INSTALLMENT DISTRIBUTION

SELECT
    payment_installments,
    COUNT(*) AS total_payments,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM payments
         WHERE payment_type = 'credit_card'),
        2
    ) AS percentage_of_credit_card_payments
FROM payments
WHERE payment_type = 'credit_card'
GROUP BY payment_installments
ORDER BY payment_installments;




USE olist_ecommerce;

-- MONTHLY AVERAGE CUSTOMER REVIEW SCORE

SELECT
    DATE_FORMAT(review_creation_date, '%Y-%m') AS review_month,
    COUNT(*) AS total_reviews,
    ROUND(AVG(review_score), 2) AS average_review_score
FROM reviews
GROUP BY DATE_FORMAT(review_creation_date, '%Y-%m')
ORDER BY review_month;



USE olist_ecommerce;

-- DELIVERY DELAY VS CUSTOMER REVIEW SCORE

SELECT
    CASE
        WHEN DATEDIFF(
            o.order_delivered_customer_date,
            o.order_estimated_delivery_date
        ) < 0 THEN 'Delivered Early'
        WHEN DATEDIFF(
            o.order_delivered_customer_date,
            o.order_estimated_delivery_date
        ) = 0 THEN 'Delivered On Time'
        ELSE 'Delivered Late'
    END AS delivery_performance,

    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score

FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY delivery_performance

ORDER BY average_review_score DESC;



USE olist_ecommerce;

-- DELIVERY DELAY DURATION VS CUSTOMER REVIEW SCORE

SELECT
    CASE
        WHEN DATEDIFF(
            o.order_delivered_customer_date,
            o.order_estimated_delivery_date
        ) BETWEEN 1 AND 3 THEN '1-3 Days Late'

        WHEN DATEDIFF(
            o.order_delivered_customer_date,
            o.order_estimated_delivery_date
        ) BETWEEN 4 AND 7 THEN '4-7 Days Late'

        WHEN DATEDIFF(
            o.order_delivered_customer_date,
            o.order_estimated_delivery_date
        ) BETWEEN 8 AND 14 THEN '8-14 Days Late'

        WHEN DATEDIFF(
            o.order_delivered_customer_date,
            o.order_estimated_delivery_date
        ) >= 15 THEN '15+ Days Late'
    END AS delay_category,

    COUNT(*) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score

FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND DATEDIFF(
      o.order_delivered_customer_date,
      o.order_estimated_delivery_date
  ) > 0

GROUP BY delay_category

ORDER BY
    CASE delay_category
        WHEN '1-3 Days Late' THEN 1
        WHEN '4-7 Days Late' THEN 2
        WHEN '8-14 Days Late' THEN 3
        WHEN '15+ Days Late' THEN 4
    END;





    USE olist_ecommerce;

-- TOP PRODUCT CATEGORIES BY REVENUE

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    ) AS product_category,

    COUNT(oi.order_item_id) AS total_items_sold,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    ROUND(SUM(oi.price), 2) AS total_revenue

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

GROUP BY product_category

ORDER BY total_revenue DESC
LIMIT 15;




USE olist_ecommerce;

-- TOP PRODUCT CATEGORIES BY QUANTITY SOLD

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    ) AS product_category,

    COUNT(oi.order_item_id) AS total_items_sold,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    ROUND(
        SUM(oi.price) / COUNT(oi.order_item_id),
        2
    ) AS average_item_price

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

GROUP BY product_category

ORDER BY total_items_sold DESC
LIMIT 15;





USE olist_ecommerce;

-- ==========================================
-- SELLER PERFORMANCE ANALYSIS
-- TOP 10 SELLERS BY REVENUE
-- ==========================================

SELECT
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY
    oi.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;





-- ==========================================
-- TOP 10 SELLERS BY ORDER VOLUME
-- ==========================================

SELECT
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY
    oi.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_orders DESC
LIMIT 10;





-- ==========================================
-- TOP 10 SELLERS BY AVERAGE REVENUE PER ORDER
-- ==========================================

SELECT
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(
        SUM(oi.price + oi.freight_value) /
        COUNT(DISTINCT oi.order_id),
        2
    ) AS average_revenue_per_order
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY
    oi.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY average_revenue_per_order DESC
LIMIT 10;





-- ==========================================
-- SELLER AVERAGE REVENUE PER ORDER
-- MINIMUM 100 ORDERS
-- ==========================================

SELECT
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(
        SUM(oi.price + oi.freight_value) /
        COUNT(DISTINCT oi.order_id),
        2
    ) AS average_revenue_per_order
FROM order_items oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
GROUP BY
    oi.seller_id,
    s.seller_city,
    s.seller_state
HAVING COUNT(DISTINCT oi.order_id) >= 100
ORDER BY average_revenue_per_order DESC
LIMIT 10;





-- ==========================================
-- SELLER PERFORMANCE BY STATE
-- ==========================================

SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS total_sellers,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(
        SUM(oi.price + oi.freight_value), 2
    ) AS total_revenue,
    ROUND(
        SUM(oi.price + oi.freight_value) /
        COUNT(DISTINCT oi.order_id), 2
    ) AS average_revenue_per_order
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY total_revenue DESC;





-- ==========================================
-- TOP 10 SELLERS CONTRIBUTION TO TOTAL REVENUE
-- ==========================================

SELECT
    seller_id,
    total_revenue,
    ROUND(
        total_revenue * 100 /
        SUM(total_revenue) OVER (),
        2
    ) AS revenue_percentage
FROM (
    SELECT
        seller_id,
        SUM(price + freight_value) AS total_revenue
    FROM order_items
    GROUP BY seller_id
) AS seller_revenue
ORDER BY total_revenue DESC
LIMIT 10;




-- ==========================================
-- DELIVERY PERFORMANCE BY SELLER
-- LATE DELIVERY RATE
-- ==========================================

SELECT
    oi.seller_id,
    s.seller_city,
    s.seller_state,

    COUNT(DISTINCT o.order_id) AS delivered_orders,

    SUM(
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS late_orders,

    ROUND(
        SUM(
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(DISTINCT o.order_id),
        2
    ) AS late_delivery_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN sellers s
    ON oi.seller_id = s.seller_id

WHERE
    o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY
    oi.seller_id,
    s.seller_city,
    s.seller_state

HAVING COUNT(DISTINCT o.order_id) >= 100

ORDER BY late_delivery_percentage DESC

LIMIT 10;




-- ==========================================
-- CORRECTED DELIVERY PERFORMANCE BY SELLER
-- LATE DELIVERY RATE
-- ==========================================

SELECT
    oi.seller_id,
    s.seller_city,
    s.seller_state,

    COUNT(DISTINCT o.order_id) AS delivered_orders,

    COUNT(DISTINCT
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN o.order_id
        END
    ) AS late_orders,

    ROUND(
        COUNT(DISTINCT
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date
                THEN o.order_id
            END
        ) * 100.0 /
        COUNT(DISTINCT o.order_id),
        2
    ) AS late_delivery_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN sellers s
    ON oi.seller_id = s.seller_id

WHERE
    o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY
    oi.seller_id,
    s.seller_city,
    s.seller_state

HAVING COUNT(DISTINCT o.order_id) >= 100

ORDER BY late_delivery_percentage DESC

LIMIT 10;





-- ==========================================
-- DELIVERY PERFORMANCE BY SELLER STATE
-- ==========================================

SELECT
    s.seller_state,

    COUNT(DISTINCT o.order_id) AS delivered_orders,

    COUNT(DISTINCT
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN o.order_id
        END
    ) AS late_orders,

    ROUND(
        COUNT(DISTINCT
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date
                THEN o.order_id
            END
        ) * 100.0 /
        COUNT(DISTINCT o.order_id),
        2
    ) AS late_delivery_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN sellers s
    ON oi.seller_id = s.seller_id

WHERE
    o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY
    s.seller_state

ORDER BY late_delivery_percentage DESC;




USE olist_ecommerce;

SELECT
    seller_state,
    COUNT(*) AS delivered_orders,
    SUM(
        CASE
            WHEN order_delivered_customer_date >
                 order_estimated_delivery_date
            THEN 1 ELSE 0
        END
    ) AS late_orders,
    ROUND(
        SUM(
            CASE
                WHEN order_delivered_customer_date >
                     order_estimated_delivery_date
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY seller_state
HAVING COUNT(*) >= 100
ORDER BY late_delivery_percentage DESC;




USE olist_ecommerce;

SELECT
    s.seller_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,

    COUNT(DISTINCT
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN o.order_id
        END
    ) AS late_orders,

    ROUND(
        COUNT(DISTINCT
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date
                THEN o.order_id
            END
        ) * 100.0 / COUNT(DISTINCT o.order_id),
        2
    ) AS late_delivery_percentage

FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN sellers s
    ON oi.seller_id = s.seller_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY s.seller_state

HAVING COUNT(DISTINCT o.order_id) >= 100

ORDER BY late_delivery_percentage DESC;




USE olist_ecommerce;

-- LATE DELIVERY PERFORMANCE BY CUSTOMER STATE

SELECT
    c.customer_state,

    COUNT(DISTINCT o.order_id) AS delivered_orders,

    COUNT(DISTINCT
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN o.order_id
        END
    ) AS late_orders,

    ROUND(
        COUNT(DISTINCT
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date
                THEN o.order_id
            END
        ) * 100.0 / COUNT(DISTINCT o.order_id),
        2
    ) AS late_delivery_percentage

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY c.customer_state

HAVING COUNT(DISTINCT o.order_id) >= 100

ORDER BY late_delivery_percentage DESC;




USE olist_ecommerce;

-- AVERAGE DELIVERY TIME BY CUSTOMER STATE

SELECT
    c.customer_state,

    COUNT(DISTINCT o.order_id) AS delivered_orders,

    ROUND(
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ),
        2
    ) AS average_delivery_days

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp IS NOT NULL

GROUP BY c.customer_state

HAVING COUNT(DISTINCT o.order_id) >= 100

ORDER BY average_delivery_days DESC;




USE olist_ecommerce;

-- ACTUAL VS ESTIMATED DELIVERY TIME

SELECT
    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_purchase_timestamp
            )
        ),
        2
    ) AS average_actual_delivery_days,

    ROUND(
        AVG(
            DATEDIFF(
                order_estimated_delivery_date,
                order_purchase_timestamp
            )
        ),
        2
    ) AS average_estimated_delivery_days,

    ROUND(
        AVG(
            DATEDIFF(
                order_estimated_delivery_date,
                order_purchase_timestamp
            )
        )
        -
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_purchase_timestamp
            )
        ),
        2
    ) AS average_days_ahead_of_estimate

FROM orders

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
  AND order_purchase_timestamp IS NOT NULL;
  
  
  
  
  USE olist_ecommerce;

-- MONTHLY DELIVERY PERFORMANCE

SELECT
    DATE_FORMAT(
        order_purchase_timestamp,
        '%Y-%m'
    ) AS purchase_month,

    COUNT(*) AS delivered_orders,

    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_purchase_timestamp
            )
        ),
        2
    ) AS average_actual_delivery_days,

    ROUND(
        AVG(
            CASE
                WHEN order_delivered_customer_date >
                     order_estimated_delivery_date
                THEN 1
                ELSE 0
            END
        ) * 100,
        2
    ) AS late_delivery_percentage

FROM orders

WHERE order_status = 'delivered'
  AND order_purchase_timestamp IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL

GROUP BY DATE_FORMAT(
    order_purchase_timestamp,
    '%Y-%m'
)

ORDER BY purchase_month;




USE olist_ecommerce;

-- MONTHLY REVENUE AND ORDER TREND

SELECT
    DATE_FORMAT(
        o.order_purchase_timestamp,
        '%Y-%m'
    ) AS purchase_month,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(oi.price + oi.freight_value),
        2
    ) AS total_revenue,

    ROUND(
        SUM(oi.price + oi.freight_value)
        / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp IS NOT NULL

GROUP BY DATE_FORMAT(
    o.order_purchase_timestamp,
    '%Y-%m'
)

ORDER BY purchase_month;




USE olist_ecommerce;

-- REVENUE CONTRIBUTION BY PRODUCT CATEGORY

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    ) AS product_category,

    COUNT(oi.order_item_id) AS total_items_sold,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    ROUND(
        SUM(oi.price + oi.freight_value),
        2
    ) AS total_revenue,

    ROUND(
        SUM(oi.price + oi.freight_value) * 100.0
        / SUM(SUM(oi.price + oi.freight_value)) OVER (),
        2
    ) AS revenue_percentage

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    )

ORDER BY total_revenue DESC;



USE olist_ecommerce;

-- AVERAGE PRODUCT PRICE BY CATEGORY

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Uncategorized'
    ) AS product_category,

    COUNT(oi.order_item_id) AS total_items_sold,

    ROUND(
        AVG(oi.price),
        2
    ) AS average_product_price,

    ROUND(
        SUM(oi.price),
        2
    ) AS total_product_revenue

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Uncategorized'
    )

ORDER BY average_product_price DESC;




USE olist_ecommerce;

-- TOP 10 BEST-SELLING PRODUCTS

SELECT
    oi.product_id,

    COALESCE(
        ct.product_category_name_english,
        NULLIF(TRIM(p.product_category_name), ''),
        'Uncategorized'
    ) AS product_category,

    COUNT(oi.order_item_id) AS total_items_sold,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    ROUND(SUM(oi.price), 2) AS total_product_revenue,

    ROUND(AVG(oi.price), 2) AS average_product_price

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY
    oi.product_id,
    product_category

ORDER BY total_items_sold DESC

LIMIT 10;




USE olist_ecommerce;

-- TOP 10 PRODUCTS BY REVENUE

SELECT
    oi.product_id,

    COALESCE(
        ct.product_category_name_english,
        NULLIF(TRIM(p.product_category_name), ''),
        'Uncategorized'
    ) AS product_category,

    COUNT(oi.order_item_id) AS total_items_sold,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    ROUND(SUM(oi.price), 2) AS total_product_revenue,

    ROUND(AVG(oi.price), 2) AS average_product_price

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY
    oi.product_id,
    product_category

ORDER BY total_product_revenue DESC

LIMIT 10;




USE olist_ecommerce;

-- CUSTOMER PURCHASE FREQUENCY

SELECT
    order_frequency,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage

FROM
(
    SELECT
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders,

        CASE
            WHEN COUNT(DISTINCT o.order_id) = 1
                THEN 'One-time Customer'
            ELSE 'Repeat Customer'
        END AS order_frequency

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
) AS customer_orders

GROUP BY order_frequency

ORDER BY total_customers DESC;




USE olist_ecommerce;

-- NUMBER OF ORDERS PLACED BY REPEAT CUSTOMERS

SELECT
    total_orders,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage

FROM
(
    SELECT
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id

    HAVING COUNT(DISTINCT o.order_id) > 1

) AS repeat_customers

GROUP BY total_orders

ORDER BY total_orders;




USE olist_ecommerce;

-- TIME BETWEEN FIRST AND SECOND PURCHASE

WITH customer_orders AS
(
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,

        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS purchase_number

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL
),

repeat_purchase_gap AS
(
    SELECT
        customer_unique_id,

        MAX(
            CASE
                WHEN purchase_number = 1
                THEN order_purchase_timestamp
            END
        ) AS first_purchase_date,

        MAX(
            CASE
                WHEN purchase_number = 2
                THEN order_purchase_timestamp
            END
        ) AS second_purchase_date

    FROM customer_orders

    WHERE purchase_number <= 2

    GROUP BY customer_unique_id

    HAVING COUNT(*) = 2
)

SELECT
    COUNT(*) AS repeat_customers,

    ROUND(
        AVG(
            DATEDIFF(
                second_purchase_date,
                first_purchase_date
            )
        ),
        2
    ) AS average_days_between_purchases,

    MIN(
        DATEDIFF(
            second_purchase_date,
            first_purchase_date
        )
    ) AS minimum_days,

    MAX(
        DATEDIFF(
            second_purchase_date,
            first_purchase_date
        )
    ) AS maximum_days

FROM repeat_purchase_gap;




USE olist_ecommerce;

-- REPEAT PURCHASE INTERVAL DISTRIBUTION

WITH customer_orders AS
(
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp,

        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS purchase_number

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL
),

repeat_purchase_gap AS
(
    SELECT
        customer_unique_id,

        MAX(
            CASE
                WHEN purchase_number = 1
                THEN order_purchase_timestamp
            END
        ) AS first_purchase_date,

        MAX(
            CASE
                WHEN purchase_number = 2
                THEN order_purchase_timestamp
            END
        ) AS second_purchase_date

    FROM customer_orders

    WHERE purchase_number <= 2

    GROUP BY customer_unique_id

    HAVING COUNT(*) = 2
),

purchase_intervals AS
(
    SELECT
        DATEDIFF(
            second_purchase_date,
            first_purchase_date
        ) AS days_between_purchases

    FROM repeat_purchase_gap
)

SELECT
    CASE
        WHEN days_between_purchases <= 30 THEN '0-30 Days'
        WHEN days_between_purchases <= 60 THEN '31-60 Days'
        WHEN days_between_purchases <= 90 THEN '61-90 Days'
        WHEN days_between_purchases <= 180 THEN '91-180 Days'
        WHEN days_between_purchases <= 365 THEN '181-365 Days'
        ELSE 'Over 365 Days'
    END AS purchase_interval,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage

FROM purchase_intervals

GROUP BY purchase_interval

ORDER BY
    CASE purchase_interval
        WHEN '0-30 Days' THEN 1
        WHEN '31-60 Days' THEN 2
        WHEN '61-90 Days' THEN 3
        WHEN '91-180 Days' THEN 4
        WHEN '181-365 Days' THEN 5
        ELSE 6
    END;
    
    
    
    
USE olist_ecommerce;

-- SPENDING COMPARISON: ONE-TIME VS REPEAT CUSTOMERS

WITH customer_orders AS
(
    SELECT
        c.customer_unique_id,
        o.order_id,

        COUNT(o.order_id) OVER (
            PARTITION BY c.customer_unique_id
        ) AS customer_order_count

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
),

order_revenue AS
(
    SELECT
        oi.order_id,

        SUM(oi.price + oi.freight_value) AS order_revenue

    FROM order_items oi

    GROUP BY oi.order_id
),

customer_spending AS
(
    SELECT
        co.customer_unique_id,

        co.customer_order_count,

        SUM(orr.order_revenue) AS total_customer_revenue,

        AVG(orr.order_revenue) AS average_order_value

    FROM customer_orders co

    JOIN order_revenue orr
        ON co.order_id = orr.order_id

    GROUP BY
        co.customer_unique_id,
        co.customer_order_count
)

SELECT
    CASE
        WHEN customer_order_count = 1
            THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,

    COUNT(*) AS total_customers,

    ROUND(
        SUM(total_customer_revenue),
        2
    ) AS total_revenue,

    ROUND(
        AVG(total_customer_revenue),
        2
    ) AS average_revenue_per_customer,

    ROUND(
        AVG(average_order_value),
        2
    ) AS average_order_value

FROM customer_spending

GROUP BY customer_type

ORDER BY total_revenue DESC;




USE olist_ecommerce;

-- MONTHLY NEW VS REPEAT CUSTOMER TREND

WITH customer_monthly_orders AS
(
    SELECT
        c.customer_unique_id,

        DATE_FORMAT(
            o.order_purchase_timestamp,
            '%Y-%m'
        ) AS purchase_month,

        COUNT(DISTINCT o.order_id) AS monthly_orders

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL

    GROUP BY
        c.customer_unique_id,
        DATE_FORMAT(
            o.order_purchase_timestamp,
            '%Y-%m'
        )
),

customer_first_purchase AS
(
    SELECT
        customer_unique_id,

        MIN(purchase_month) AS first_purchase_month

    FROM customer_monthly_orders

    GROUP BY customer_unique_id
)

SELECT
    cmo.purchase_month,

    COUNT(DISTINCT cmo.customer_unique_id) AS total_customers,

    COUNT(
        DISTINCT CASE
            WHEN cmo.purchase_month = cfp.first_purchase_month
            THEN cmo.customer_unique_id
        END
    ) AS new_customers,

    COUNT(
        DISTINCT CASE
            WHEN cmo.purchase_month > cfp.first_purchase_month
            THEN cmo.customer_unique_id
        END
    ) AS returning_customers

FROM customer_monthly_orders cmo

JOIN customer_first_purchase cfp
    ON cmo.customer_unique_id = cfp.customer_unique_id

GROUP BY cmo.purchase_month

ORDER BY cmo.purchase_month;




USE olist_ecommerce;

-- MONTHLY RETURNING CUSTOMER RATE

WITH customer_monthly_orders AS
(
    SELECT
        c.customer_unique_id,

        DATE_FORMAT(
            o.order_purchase_timestamp,
            '%Y-%m'
        ) AS purchase_month

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL

    GROUP BY
        c.customer_unique_id,
        DATE_FORMAT(
            o.order_purchase_timestamp,
            '%Y-%m'
        )
),

customer_first_purchase AS
(
    SELECT
        customer_unique_id,
        MIN(purchase_month) AS first_purchase_month

    FROM customer_monthly_orders

    GROUP BY customer_unique_id
)

SELECT
    cmo.purchase_month,

    COUNT(DISTINCT cmo.customer_unique_id) AS total_customers,

    COUNT(
        DISTINCT CASE
            WHEN cmo.purchase_month > cfp.first_purchase_month
            THEN cmo.customer_unique_id
        END
    ) AS returning_customers,

    ROUND(
        COUNT(
            DISTINCT CASE
                WHEN cmo.purchase_month > cfp.first_purchase_month
                THEN cmo.customer_unique_id
            END
        ) * 100.0
        / COUNT(DISTINCT cmo.customer_unique_id),
        2
    ) AS returning_customer_percentage

FROM customer_monthly_orders cmo

JOIN customer_first_purchase cfp
    ON cmo.customer_unique_id = cfp.customer_unique_id

GROUP BY cmo.purchase_month

ORDER BY cmo.purchase_month;




USE olist_ecommerce;

-- CUSTOMER COHORT RETENTION ANALYSIS

WITH customer_monthly_orders AS
(
    SELECT DISTINCT
        c.customer_unique_id,

        DATE_FORMAT(
            o.order_purchase_timestamp,
            '%Y-%m'
        ) AS purchase_month

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL
),

customer_cohorts AS
(
    SELECT
        customer_unique_id,
        MIN(purchase_month) AS cohort_month

    FROM customer_monthly_orders

    GROUP BY customer_unique_id
),

cohort_activity AS
(
    SELECT
        cc.cohort_month,
        cmo.purchase_month,

        TIMESTAMPDIFF(
            MONTH,
            STR_TO_DATE(
                CONCAT(cc.cohort_month, '-01'),
                '%Y-%m-%d'
            ),
            STR_TO_DATE(
                CONCAT(cmo.purchase_month, '-01'),
                '%Y-%m-%d'
            )
        ) AS months_since_first_purchase,

        COUNT(DISTINCT cmo.customer_unique_id) AS active_customers

    FROM customer_monthly_orders cmo

    JOIN customer_cohorts cc
        ON cmo.customer_unique_id = cc.customer_unique_id

    GROUP BY
        cc.cohort_month,
        cmo.purchase_month
),

cohort_sizes AS
(
    SELECT
        cohort_month,
        COUNT(*) AS cohort_size

    FROM customer_cohorts

    GROUP BY cohort_month
)

SELECT
    ca.cohort_month,
    ca.months_since_first_purchase,
    cs.cohort_size,
    ca.active_customers,

    ROUND(
        ca.active_customers * 100.0 / cs.cohort_size,
        2
    ) AS retention_percentage

FROM cohort_activity ca

JOIN cohort_sizes cs
    ON ca.cohort_month = cs.cohort_month

ORDER BY
    ca.cohort_month,
    ca.months_since_first_purchase;
    
    
    
    
USE olist_ecommerce;

-- FINAL DATABASE RECORD COUNT CHECK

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

SELECT
    YEAR(order_purchase_timestamp) AS order_year,
    MONTH(order_purchase_timestamp) AS order_month,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'delivered' THEN 1 ELSE 0 END) AS delivered_orders
FROM orders
WHERE order_purchase_timestamp >= '2018-08-01'
  AND order_purchase_timestamp < '2018-11-01'
GROUP BY
    YEAR(order_purchase_timestamp),
    MONTH(order_purchase_timestamp)
ORDER BY
    order_year,
    order_month;
    
    
    
    
# Average Days to Second Purchase 
 
USE olist_ecommerce;

WITH ranked_orders AS
(
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp,

        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp, o.order_id
        ) AS purchase_number

    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL
),

repeat_purchase_gaps AS
(
    SELECT
        customer_unique_id,

        MAX(CASE
            WHEN purchase_number = 1
            THEN order_purchase_timestamp
        END) AS first_purchase,

        MAX(CASE
            WHEN purchase_number = 2
            THEN order_purchase_timestamp
        END) AS second_purchase

    FROM ranked_orders

    WHERE purchase_number <= 2

    GROUP BY customer_unique_id

    HAVING COUNT(*) = 2
)

SELECT
    COUNT(*) AS repeat_customers,
    ROUND(
        AVG(TIMESTAMPDIFF(
            DAY,
            first_purchase,
            second_purchase
        )),
        2
    ) AS average_days_to_second_purchase

FROM repeat_purchase_gaps;





#KPI 4 — Customers Returning Within 30 Days

USE olist_ecommerce;

WITH ranked_orders AS
(
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp,

        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp, o.order_id
        ) AS purchase_number

    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL
),

repeat_purchase_gaps AS
(
    SELECT
        customer_unique_id,
        MAX(CASE WHEN purchase_number = 1
            THEN order_purchase_timestamp END) AS first_purchase,
        MAX(CASE WHEN purchase_number = 2
            THEN order_purchase_timestamp END) AS second_purchase

    FROM ranked_orders
    WHERE purchase_number <= 2
    GROUP BY customer_unique_id
    HAVING COUNT(*) = 2
)

SELECT
    COUNT(*) AS repeat_customers,
    SUM(
        TIMESTAMPDIFF(DAY, first_purchase, second_purchase) <= 30
    ) AS customers_returning_within_30_days,

    ROUND(
        100.0 * SUM(
            TIMESTAMPDIFF(DAY, first_purchase, second_purchase) <= 30
        ) / COUNT(*),
        2
    ) AS returning_within_30_days_percentage

FROM repeat_purchase_gaps;




-- REPEAT PURCHASE INTERVAL SUMMARY TABLE


USE olist_ecommerce;

CREATE TABLE repeat_purchase_intervals AS

WITH customer_orders AS
(
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp,

        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS purchase_number

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL
),

repeat_purchase_gap AS
(
    SELECT
        customer_unique_id,

        MAX(CASE WHEN purchase_number = 1
            THEN order_purchase_timestamp END) AS first_purchase_date,

        MAX(CASE WHEN purchase_number = 2
            THEN order_purchase_timestamp END) AS second_purchase_date

    FROM customer_orders
    WHERE purchase_number <= 2
    GROUP BY customer_unique_id
    HAVING COUNT(*) = 2
),

purchase_intervals AS
(
    SELECT
        DATEDIFF(
            second_purchase_date,
            first_purchase_date
        ) AS days_between_purchases
    FROM repeat_purchase_gap
)

SELECT
    CASE
        WHEN days_between_purchases <= 30 THEN '0-30 Days'
        WHEN days_between_purchases <= 60 THEN '31-60 Days'
        WHEN days_between_purchases <= 90 THEN '61-90 Days'
        WHEN days_between_purchases <= 180 THEN '91-180 Days'
        WHEN days_between_purchases <= 365 THEN '181-365 Days'
        ELSE 'Over 365 Days'
    END AS purchase_interval,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage

FROM purchase_intervals

GROUP BY purchase_interval

ORDER BY
    CASE purchase_interval
        WHEN '0-30 Days' THEN 1
        WHEN '31-60 Days' THEN 2
        WHEN '61-90 Days' THEN 3
        WHEN '91-180 Days' THEN 4
        WHEN '181-365 Days' THEN 5
        ELSE 6
    END;
    
    
    
    
    CREATE OR REPLACE VIEW repeat_purchase_frequency AS
SELECT
    order_count AS delivered_orders_per_customer,
    COUNT(*) AS customer_count
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM customers c
    INNER JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
    HAVING COUNT(DISTINCT o.order_id) > 1
) AS customer_orders
GROUP BY order_count
ORDER BY order_count;




SELECT *
FROM repeat_purchase_frequency
ORDER BY delivered_orders_per_customer;
