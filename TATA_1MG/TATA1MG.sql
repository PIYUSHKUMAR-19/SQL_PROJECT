#taking access to database tata1mg_db
USE tata1mg_db;

#number of table
SELECT COUNT(*) AS total_tables
FROM information_schema.tables
WHERE table_schema = DATABASE()
AND table_type = 'BASE TABLE';

#seeing the table names
SHOW TABLES;

#records in cities
SELECT COUNT(*) FROM cities;

#Records in consultations
SELECT COUNT(*) FROM consultations;

#Records in customers
SELECT COUNT(*) FROM customers;

#Records in lab_bookings
SELECT COUNT(*) AS RECORD_COUNT FROM lab_bookings;


#Records in lab_tests
SELECT COUNT(*) AS RECORD_COUNT FROM lab_tests;


#Records in order_items
SELECT COUNT(*) AS RECORD_COUNT FROM order_items;

#Records in orders
SELECT COUNT(*) AS RECORD_COUNT FROM orders;

#Records in phlebotomists
SELECT COUNT(*) AS RECORD_COUNT FROM phlebotomists;


#Records in products
SELECT COUNT(*) AS RECORD_COUNT FROM products;

#total orders count
SELECT COUNT(order_id) AS TOTAL_ORDER from orders;

#total delivered order
SELECT COUNT(order_id) AS TOTAL_ORDER_DELIVERED from orders
WHERE order_status = "Delivered";


#PERCENTAGE OF ORDERS DELIVERED
SELECT
    ROUND(
        (COUNT(CASE WHEN order_status = 'Delivered' THEN 1 END) * 100.0)
        / COUNT(*),
        2
    ) AS delivered_percentage
FROM orders;

#total sale amount
SELECT SUM(order_value) AS TOTAL_SALE FROM orders
WHERE order_status = "Delivered";

#AVERAGE ORDER VALUE
SELECT ROUND(SUM(order_value)/COUNT(order_id),2) AS AOV FROM orders;

#distribution of order_status
SELECT  order_status,
COUNT(order_id) AS ORDER_COUNT
FROM orders
GROUP BY order_status
ORDER BY ORDER_COUNT DESC;

#odered_count from starting to ending
SELECT
    DATE_FORMAT(order_datetime, '%Y-%m') AS order_month,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY DATE_FORMAT(order_datetime, '%Y-%m')
ORDER BY order_month;


#monthwise order count
SELECT
    DATE_FORMAT(order_datetime, '%m') AS order_month,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY DATE_FORMAT(order_datetime, '%m')
ORDER BY total_orders;

#he monthly revenue trend from January 2025 to October 2026
SELECT
    DATE_FORMAT(order_datetime, '%Y-%m') AS order_month,
    SUM(order_value) AS TOTAL_SALE
FROM orders
GROUP BY DATE_FORMAT(order_datetime, '%Y-%m')
ORDER BY order_month;

#MONTH WISE REVENNUE 
SELECT
    DATE_FORMAT(order_datetime, '%m') AS order_month,
    SUM(order_value) AS TOTAL_SALE
FROM orders
GROUP BY DATE_FORMAT(order_datetime, '%m')
ORDER BY order_month;



#MONTH WISE AVERAGE REVENNUE 
SELECT
    DATE_FORMAT(order_datetime, '%m') AS order_month,
    ROUND(SUM(order_value)/COUNT(order_id),2) AS AOR
FROM orders
GROUP BY DATE_FORMAT(order_datetime, '%m')
ORDER BY order_month;

#PAYMENT DISTRIBUTION
SELECT
    payment_mode,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders),
        2
    ) AS order_percentage
FROM orders
GROUP BY payment_mode
ORDER BY total_orders DESC;

#Which payment mode generates the highest delivered-order revenue?
SELECT 
      payment_mode,
	  SUM(order_value) AS REVENUE
FROM
orders
WHERE order_status='Delivered'
GROUP BY payment_mode
ORDER BY REVENUE DESC
LIMIT 1;

#What is the month-over-month percentage growth in delivered revenue?
WITH monthly_revenue AS
(
    SELECT
        DATE_FORMAT(order_datetime, '%Y-%m') AS order_month,
        SUM(order_value) AS total_revenue
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY DATE_FORMAT(order_datetime, '%Y-%m')
),

revenue_comparison AS
(
    SELECT
        order_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY order_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)

SELECT
    order_month,
    ROUND(total_revenue, 2) AS current_month_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,

    ROUND(
        (total_revenue - previous_month_revenue)
        * 100.0 / NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_growth_percentage

FROM revenue_comparison
ORDER BY order_month;


#TOP_10_DAYS _ACC_TO_REVENUE
SELECT 
    DATE_FORMAT(order_datetime, '%Y-%m-%d') AS order_date,
    ROUND(SUM(order_value), 2) AS daywise_revenue
FROM orders
WHERE order_status = 'Delivered'
GROUP BY DATE_FORMAT(order_datetime, '%Y-%m-%d')
ORDER BY daywise_revenue DESC
LIMIT 10;
        

#TOP_10_DAYS _ACC_TO_TOTAL_ORDER
SELECT 
    DATE_FORMAT(order_datetime, '%Y-%m-%d') AS order_date,
    COUNT(order_id) TOTAL_ORDER
FROM orders
WHERE order_status = 'Delivered'
GROUP BY DATE_FORMAT(order_datetime, '%Y-%m-%d')
ORDER BY TOTAL_ORDER DESC
LIMIT 10;




#HOURWISE WHICH DAY HAVE MORE ORDER
SELECT
    DAYNAME(order_datetime) AS day_of_week,
    HOUR(order_datetime) AS order_hour,
    COUNT(order_id) AS total_orders

FROM orders

GROUP BY
    DAYOFWEEK(order_datetime),
    DAYNAME(order_datetime),
    HOUR(order_datetime)

ORDER BY total_orders DESC
LIMIT 10;


#GENDER WISE ORDER COUNT
SELECT 
		C.gender,
        C.age_group,
		COUNT(O.order_id) TOTAL_ORDER
        
FROM customers AS C
INNER JOIN orders AS O
    ON C.customer_id = O.customer_id

GROUP BY   C.gender,C.age_group
ORDER BY TOTAL_ORDER DESC;
        
        
#GENDER WISE REVENBUE
SELECT 
		C.gender,
        C.age_group,
		SUM(O.order_value) AS REVENUE
        
FROM customers AS C
INNER JOIN orders AS O
    ON C.customer_id = O.customer_id

GROUP BY   C.gender,C.age_group
ORDER BY REVENUE DESC;       



#Which cities and regions have the highest number of registered customers?
 SELECT
        C.region,
        C.state,
        C.city_name,
		COUNT(CU.customer_id) TOTAL_CUSTOMER
 FROM cities AS C
 LEFT JOIN customers AS CU
  ON C.city_id=CU.city_id
  
GROUP BY
    
    C.city_name,
    C.state,
    C.region

ORDER BY TOTAL_CUSTOMER DESC;  



#acquisition distribution
SELECT
    acquisition_channel,
    COUNT(customer_id) AS total_customers,
    ROUND(
        COUNT(customer_id) * 100.0 /
        (SELECT COUNT(*) FROM customers),
        2
    ) AS customer_percentage
FROM customers
GROUP BY acquisition_channel
ORDER BY total_customers DESC;


#MONTHWISE CUSTOMER COUNT
SELECT
    DATE_FORMAT(signup_date, '%Y-%m') AS registration_month,
    COUNT(customer_id) AS new_customers
FROM customers
GROUP BY DATE_FORMAT(signup_date, '%Y-%m')
ORDER BY registration_month;
  
  

#acquisition distribution 
SELECT
    C.acquisition_channel,
    SUM(O.order_value) AS TOTAL_REVENUE,
    ROUND(
        SUM(O.order_value) * 100.0 /
        (SELECT COUNT(*) FROM customers),
        2
    ) AS AVERAGE_REVENUE
FROM customers AS C
INNER JOIN orders AS O
 ON C.customer_id=O.customer_id
 
GROUP BY acquisition_channel
ORDER BY TOTAL_REVENUE DESC;
  



WITH customer_order_count AS
(
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY customer_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-Time Customer'
        WHEN total_orders > 1 THEN 'Repeat Customer'
    END AS customer_type,

    COUNT(customer_id) AS total_customers

FROM customer_order_count

GROUP BY customer_type
ORDER BY total_customers DESC;



WITH customer_order_count AS
(
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY customer_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage

FROM customer_order_count

GROUP BY customer_type
ORDER BY total_customers DESC;



WITH customer_order_count AS
(
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY customer_id
    HAVING COUNT(order_id) > 1
)

SELECT
    COUNT(customer_id) AS total_repeat_customers,
    ROUND(AVG(total_orders), 2) AS avg_orders_per_customer
FROM customer_order_count;
 
 
 
#top10 revenue generating customer
SELECT
    C.customer_id,
    C.customer_name,

    COUNT(O.order_id) AS total_delivered_orders,

    ROUND(SUM(O.order_value), 2) AS lifetime_revenue

FROM customers AS C

INNER JOIN orders AS O
    ON C.customer_id = O.customer_id

WHERE O.order_status = 'Delivered'

GROUP BY
    C.customer_id,
    C.customer_name

ORDER BY lifetime_revenue DESC

LIMIT 10; 

#top category
SELECT
    P.category,

    SUM(OI.quantity) AS total_units_sold,

    ROUND(
        SUM(OI.quantity * OI.unit_price), 2
    ) AS total_revenue

FROM orders AS O

INNER JOIN order_items AS OI
    ON O.order_id = OI.order_id

INNER JOIN products AS P
    ON OI.product_id = P.product_id

WHERE
    O.order_status = 'Delivered'
    AND OI.item_status = 'Fulfilled'

GROUP BY P.category

ORDER BY total_units_sold DESC;


#TOP PRODUCT BASIS OF QUANTITY SOLD
SELECT
		P.product_name,
        
        SUM(OI.quantity) TOTAL_QUANTITY
        
FROM products AS P
INNER JOIN order_items AS OI    
    ON P.product_id=OI.product_id
    
GROUP BY product_name  
ORDER BY  TOTAL_QUANTITY DESC;
        
        
        
#REVENUE PRODUCT
 SELECT
    P.product_id,
    P.product_name,
    P.category,
    P.brand_type,

    SUM(OI.quantity) AS total_units_sold,

    ROUND(
        SUM(OI.quantity * OI.unit_price), 2
    ) AS total_revenue

FROM orders AS O

INNER JOIN order_items AS OI
    ON O.order_id = OI.order_id

INNER JOIN products AS P
    ON OI.product_id = P.product_id

WHERE
    O.order_status = 'Delivered'
    AND OI.item_status = 'Fulfilled'

GROUP BY
    P.product_id,
    P.product_name,
    P.category,
    P.brand_type

ORDER BY total_revenue DESC

LIMIT 20;    





SELECT
    P.brand_type,

    SUM(OI.quantity) AS total_units_sold,

    ROUND(
        SUM(OI.quantity * OI.unit_price), 2
    ) AS total_revenue

FROM orders AS O

INNER JOIN order_items AS OI
    ON O.order_id = OI.order_id

INNER JOIN products AS P
    ON OI.product_id = P.product_id

WHERE
    O.order_status = 'Delivered'
    AND OI.item_status = 'Fulfilled'

GROUP BY P.brand_type

ORDER BY total_revenue DESC;




WITH brand_revenue AS
(
    SELECT
        P.brand_type,
        SUM(OI.quantity) AS total_units_sold,
        SUM(OI.quantity * OI.unit_price) AS total_revenue

    FROM orders AS O

    INNER JOIN order_items AS OI
        ON O.order_id = OI.order_id

    INNER JOIN products AS P
        ON OI.product_id = P.product_id

    WHERE
        O.order_status = 'Delivered'
        AND OI.item_status = 'Fulfilled'

    GROUP BY P.brand_type
)

SELECT
    brand_type,
    total_units_sold,
    ROUND(total_revenue, 2) AS total_revenue,

    ROUND(
        total_revenue * 100.0 / SUM(total_revenue) OVER (),
        2
    ) AS revenue_percentage

FROM brand_revenue
ORDER BY total_revenue DESC;










SELECT
    category,
    brand_type,

    COUNT(product_id) AS total_products,

    ROUND(AVG(mrp), 2) AS average_mrp,

    ROUND(AVG(selling_price), 2) AS average_selling_price,

    ROUND(
        AVG(mrp - selling_price), 2
    ) AS average_price_difference

FROM products

GROUP BY
    category,
    brand_type

ORDER BY average_price_difference DESC;






SELECT
    P.category,

    COUNT(OI.order_item_id) AS total_order_items,

    SUM(
        CASE
            WHEN OI.item_status = 'Out of Stock' THEN 1
            ELSE 0
        END
    ) AS out_of_stock_items,

    ROUND(
        SUM(
            CASE
                WHEN OI.item_status = 'Out of Stock' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(OI.order_item_id),
        2
    ) AS out_of_stock_percentage

FROM order_items AS OI

INNER JOIN products AS P
    ON OI.product_id = P.product_id

GROUP BY P.category

ORDER BY out_of_stock_percentage DESC; 



#SUBSTITION PERCENTAGE
SELECT
    COUNT(DISTINCT O.order_id) AS total_orders,

    COUNT(DISTINCT
        CASE
            WHEN OI.substituted_from_product_id IS NOT NULL
            THEN O.order_id
        END
    ) AS substitution_orders,

    ROUND(
        COUNT(DISTINCT
            CASE
                WHEN OI.substituted_from_product_id IS NOT NULL
                THEN O.order_id
            END
        ) * 100.0 /
        NULLIF(COUNT(DISTINCT O.order_id), 0),
        2
    ) AS substitution_percentage

FROM orders AS O

LEFT JOIN order_items AS OI
    ON O.order_id = OI.order_id;
       



#WHICH BRAND ORDER IS REPLACED MORE
SELECT
    P.product_name AS original_branded_product,

    COUNT(*) AS substitution_count

FROM order_items AS OI

INNER JOIN products AS P
    ON OI.substituted_from_product_id = P.product_id

WHERE OI.substituted_from_product_id IS NOT NULL

GROUP BY
    P.product_id,
    P.product_name

ORDER BY substitution_count DESC

LIMIT 10;



SELECT
    P1.product_id,
    P1.product_name AS original_branded_product,

    COUNT(*) AS substitution_count,

    COUNT(DISTINCT OI.order_id) AS orders_with_substitution,

    SUM(OI.quantity) AS generic_units_sold

FROM order_items AS OI

INNER JOIN products AS P1
    ON OI.substituted_from_product_id = P1.product_id

INNER JOIN products AS P2
    ON OI.product_id = P2.product_id

WHERE
    P1.brand_type = 'Branded'
    AND P2.brand_type = 'Generic'

GROUP BY
    P1.product_id,
    P1.product_name

ORDER BY substitution_count DESC

LIMIT 10;





SELECT
    CASE
        WHEN P.requires_rx = 1 THEN 'Prescription Required'
        ELSE 'Non-Prescription'
    END AS prescription_type,

    SUM(OI.quantity) AS total_units_sold,

    COUNT(DISTINCT O.order_id) AS total_orders,

    ROUND(
        SUM(OI.quantity * OI.unit_price), 2
    ) AS total_revenue

FROM orders AS O

INNER JOIN order_items AS OI
    ON O.order_id = OI.order_id

INNER JOIN products AS P
    ON OI.product_id = P.product_id

WHERE
    O.order_status = 'Delivered'
    AND OI.item_status = 'Fulfilled'

GROUP BY P.requires_rx

ORDER BY total_revenue DESC;



SELECT
    CASE
        WHEN P.requires_rx = 1 THEN 'Prescription Required'
        ELSE 'Non-Prescription'
    END AS prescription_type,

    SUM(OI.quantity) AS total_units_sold,

    COUNT(DISTINCT O.order_id) AS total_orders,

    ROUND(
        SUM(OI.quantity * OI.unit_price), 2
    ) AS total_revenue

FROM orders AS O

INNER JOIN order_items AS OI
    ON O.order_id = OI.order_id

INNER JOIN products AS P
    ON OI.product_id = P.product_id

WHERE
    O.order_status = 'Delivered'
    AND OI.item_status = 'Fulfilled'

GROUP BY P.requires_rx

ORDER BY total_revenue DESC;



