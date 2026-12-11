/*select current_database();
select* from customers;
select Count(*) from customers;
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;
select * from orders;
select Count(*) from orders;

select count(*) from products;


/*CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city VARCHAR(100),
    seller_state VARCHAR(5)
);*/

select count(*) from sellers;

/*CREATE TABLE payments (
    order_id VARCHAR(50) NOT NULL,
    payment_sequential INTEGER NOT NULL,
    payment_type VARCHAR(30),
    payment_installments INTEGER,
    payment_value NUMERIC(10,2),

    CONSTRAINT pk_payments
        PRIMARY KEY (order_id, payment_sequential),

    CONSTRAINT fk_payments_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);*/

select count(*) from payments;


/*CREATE TABLE reviews (
    review_id VARCHAR(50) NOT NULL,
    order_id VARCHAR(50) NOT NULL,
    review_score INTEGER,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP,

    CONSTRAINT pk_reviews
        PRIMARY KEY (review_id, order_id),

    CONSTRAINT fk_reviews_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);*/

select count(*) from reviews;


/*CREATE TABLE category_translation (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);*/

select count(*) from category_translation;


/*CREATE TABLE geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat NUMERIC(12,8),
    geolocation_lng NUMERIC(12,8),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(5)
);*/
select count(*) from geolocation;

select 'customers' as table_name, count(*) as total_row from customers
union all
select 'orders', count(*) from orders
union all
select 'order_items', count(*) from order_item
union all
select 'products', count(*) from products
union all
select 'sellers', count(*) from sellers
union all
select 'geolocation', count(*) from geolocation
union all
select 'payments', count(*) from payments
union all 
select 'reviews', count(*) from reviews
union all 
select 'category_translation', count(*) from category_translation;


/*-- Orders without a matching customer
SELECT COUNT(*) AS unmatched_customers
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Order items without matching orders
SELECT COUNT(*) AS unmatched_orders
FROM order_item oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Order items without matching products
SELECT COUNT(*) AS unmatched_products
FROM order_item oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Order items without matching sellers
SELECT COUNT(*) AS unmatched_sellers
FROM order_item oi
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;


-- Orders → Customers
ALTER TABLE orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

-- Order Items → Products
ALTER TABLE order_item
ADD CONSTRAINT fk_order_items_products
FOREIGN KEY (product_id)
REFERENCES products(product_id);

-- Order Items → Sellers
ALTER TABLE order_item
ADD CONSTRAINT fk_order_items_sellers
FOREIGN KEY (seller_id)
REFERENCES sellers(seller_id);*/


SELECT
    tc.table_name,
    tc.constraint_name,
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.constraint_schema = kcu.constraint_schema
JOIN information_schema.constraint_column_usage ccu
    ON tc.constraint_name = ccu.constraint_name
    AND tc.constraint_schema = ccu.constraint_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.constraint_schema = 'public'
ORDER BY tc.table_name;


SELECT
    'Orders → Customers' AS relationship,
    COUNT(*) AS unmatched_records
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'Order Items → Orders',
    COUNT(*)
FROM order_item oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Order Items → Products',
    COUNT(*)
FROM order_item oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'Order Items → Sellers',
    COUNT(*)
FROM order_item oi
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT
    'Payments → Orders',
    COUNT(*)
FROM payments p
LEFT JOIN orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Reviews → Orders',
    COUNT(*)
FROM reviews r
LEFT JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;



---------========Sales Performance Analysis===========--------------



------Overall sales and AOV-------

select* from order_item;
select count(distinct(order_id)) from orders;
select count(distinct(customer_unique_id)) from customers;
select sum(price) as total_sales_value from order_item;
select sum(oi.price)/count(distinct(o.order_id)) as AOV 
from order_item oi join orders o on oi.order_id= o.order_id;

select sum(oi.price) as total_sales_value,
count(distinct(o.order_id)) as total_orders,
count(distinct(c.customer_unique_id)) as total_unique_customers,
round(sum(oi.price)/count(distinct(o.order_id)),2) as AOV 
from orders o left join order_item oi on o.order_id= oi.order_id
left join customers c on o.customer_id= c.customer_id;


--------Monthly sales trends and growth--------

select * from orders;
select date_trunc('month',o.order_purchase_timestamp) as sales_month,
sum(oi.price) as monthly_total_sales_value, 
count(distinct(o.order_id)) as Number_of_unique_orders_per_month,
round(sum(oi.price)/count(distinct(o.order_id)),2) 
as Average_order_value_per_month
from orders o left join order_item oi on o.order_id = oi.order_id
GROUP BY sales_month;

select * from orders;
select date_trunc('month',o.order_purchase_timestamp) as sales_month,
sum(oi.price) as monthly_total_sales_value, 
count(distinct(o.order_id)) as Number_of_unique_orders_per_month,
round(sum(oi.price)/count(distinct(o.order_id)),2) 
as Average_order_value_per_month
from orders o left join order_item oi on o.order_id = oi.order_id
WHERE o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY sales_month
order by sales_month;

select * from orders;


select date_trunc('year',o.order_purchase_timestamp) as sales_year,
sum(oi.price) as yearly_total_sales_value, 
count(distinct(o.order_id)) as Number_of_unique_orders_per_year,
round(sum(oi.price)/count(distinct(o.order_id)),2) 
as Average_order_value_per_year
from orders o left join order_item oi on o.order_id = oi.order_id
WHERE(
        o.order_purchase_timestamp >= '2017-01-01'
        AND o.order_purchase_timestamp < '2017-09-01'
    )
    OR
    (
        o.order_purchase_timestamp >= '2018-01-01'
        AND o.order_purchase_timestamp < '2018-09-01'
    )
GROUP BY sales_year
ORDER BY sales_year;

WITH yearly_sales AS (
    SELECT
        DATE_TRUNC('year', o.order_purchase_timestamp) AS sales_year,
        SUM(oi.price) AS yearly_total_sales_value,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS average_order_value
    FROM orders o
    LEFT JOIN order_item oi
        ON o.order_id = oi.order_id
    WHERE
        (o.order_purchase_timestamp >= '2017-01-01'
         AND o.order_purchase_timestamp < '2017-09-01')
        OR
        (o.order_purchase_timestamp >= '2018-01-01'
         AND o.order_purchase_timestamp < '2018-09-01')
    GROUP BY DATE_TRUNC('year', o.order_purchase_timestamp)
)
SELECT *,
    ROUND(
        (yearly_total_sales_value -
         LAG(yearly_total_sales_value) OVER (ORDER BY sales_year))
        /
        NULLIF(LAG(yearly_total_sales_value) OVER (ORDER BY sales_year), 0)
        * 100, 2
    ) AS sales_growth_percentage
FROM yearly_sales
ORDER BY sales_year;
select * from order_item;


------Category performance----------


with percentage_category_sales as
(Select p.product_category_name_english, 
sum(oi.price) as total_sales, 
(count(distinct(oi.order_id))) as category_unique_order
from products p 
join order_item oi on p.product_id= oi.product_id
group by p.product_category_name_english
order by total_sales desc)

select product_category_name_english,
total_sales,
category_unique_order,
SUM(total_sales) OVER() as overall_sales,
ROUND(
    total_sales / SUM(total_sales) OVER() * 100,
    2
) as sales_contribution_percentage,
dense_rank() over(order by total_sales desc) as catogory_rank
from percentage_category_sales
order by total_sales desc;


--------Seller performance----------


select * from sellers;
select * from order_item;


select s.seller_id,
s.seller_state,
sum(oi.price) as total_sales,
count(distinct(oi.order_id)) as num_of_unique_order,
round(sum(oi.price)/ count(distinct(oi.order_id)),2) as Avg_sales_per_order,
dense_rank() over(order by sum(oi.price) desc) as seller_rank 
from sellers s join order_item oi on
s.seller_id= oi.seller_id
group by s.seller_id
having count(distinct(oi.order_id)) >= 10
order by total_sales desc, Avg_sales_per_order asc
limit 10;


----------=========Customer Behaviour Analysis=========------------


----------New vs repeat customers----------

select * from orders;

select c.customer_unique_id,
count(distinct(o.order_id)) as num_of_order,
case 
when count(distinct(o.order_id)) = 1 then 'One_time_customer'
when count(distinct(o.order_id)) >1 then 'Repeat_customer'
 end as customer_purchase_type
from customers c join orders o
on c.customer_id= o.customer_id
group by  c.customer_unique_id;



with customer_distribution as
(select c.customer_unique_id,
count(distinct(o.order_id)) as num_of_order,
case 
when count(distinct(o.order_id)) = 1 then 'One_time_customer'
when count(distinct(o.order_id)) >1 then 'Repeat_customer'
 end as customer_purchase_type
from customers c join orders o
on c.customer_id= o.customer_id
group by  c.customer_unique_id)

select 
count(distinct customer_unique_id ) as total_customer,
count(case
when num_of_order = 1 then 'One_time_customer'
end)as number_of_one_time_customer,

count(case
when num_of_order >1 then 'Repeat_customer'
end) as number_of_repeat_customer,

round(count(case
when num_of_order = 1 then 1
end)*100.0/ count(distinct customer_unique_id ),2) as 
one_time_customer_percentage,

round(count(case
when num_of_order >1 then 1
end)*100.0/  count(distinct customer_unique_id ),2) as 
repeat_customer_percentage
from customer_distribution;




WITH customer_distribution AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS num_of_order,

        CASE
            WHEN COUNT(DISTINCT o.order_id) = 1
                THEN 'One_time_customer'
            WHEN COUNT(DISTINCT o.order_id) > 1
                THEN 'Repeat_customer'
        END AS customer_purchase_type,

        SUM(oi.price) AS total_sales

    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_item oi
        ON o.order_id = oi.order_id

    GROUP BY c.customer_unique_id
)

SELECT
    customer_purchase_type,

    COUNT(DISTINCT customer_unique_id) AS total_customers,

    SUM(total_sales) AS total_sales,

    ROUND(
        SUM(total_sales) /
        COUNT(DISTINCT customer_unique_id),
        2
    ) AS avg_sales_per_customer,

    ROUND(
        SUM(total_sales) * 100.0 /
        SUM(SUM(total_sales)) OVER (),
        2
    ) AS sales_contribution_percentage

FROM customer_distribution

GROUP BY customer_purchase_type
ORDER BY total_sales DESC;


SELECT
    COUNT(DISTINCT c.customer_unique_id) AS customers_without_order_items,
    COUNT(DISTINCT o.order_id) AS orders_without_order_items
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
LEFT JOIN order_item oi
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;

SELECT
    COUNT(DISTINCT c.customer_unique_id) AS customers_with_order_items
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE EXISTS (
    SELECT 1
    FROM order_item oi
    WHERE oi.order_id = o.order_id
);


WITH customer_order_count AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customers_with_items AS (
    SELECT DISTINCT
        c.customer_unique_id
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE EXISTS (
        SELECT 1
        FROM order_item oi
        WHERE oi.order_id = o.order_id
    )
)

SELECT
    CASE
        WHEN coc.total_orders = 1 THEN 'One-time customer'
        WHEN coc.total_orders > 1 THEN 'Repeat customer'
    END AS customer_type,

    COUNT(DISTINCT coc.customer_unique_id) AS total_customers

FROM customer_order_count coc
JOIN customers_with_items cwi
    ON coc.customer_unique_id = cwi.customer_unique_id

GROUP BY
    CASE
        WHEN coc.total_orders = 1 THEN 'One-time customer'
        WHEN coc.total_orders > 1 THEN 'Repeat customer'
    END;




WITH customer_order_count AS (
    -- Count all orders for each customer
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_sales AS (
    -- Calculate product sales for each customer
    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS total_sales
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_item oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
),

customer_analysis AS (
    -- Combine customer classification with sales
    SELECT
        coc.customer_unique_id,
        coc.total_orders,
        CASE
            WHEN coc.total_orders = 1
                THEN 'One-time customer'
            WHEN coc.total_orders > 1
                THEN 'Repeat customer'
        END AS customer_type,
        cs.total_sales
    FROM customer_order_count coc
    JOIN customer_sales cs
        ON coc.customer_unique_id = cs.customer_unique_id
)

SELECT
    customer_type,

    COUNT(DISTINCT customer_unique_id) AS total_customers,

    SUM(total_sales) AS total_sales,

    ROUND(
        SUM(total_sales) /
        COUNT(DISTINCT customer_unique_id),
        2
    ) AS avg_sales_per_customer,

    ROUND(
        SUM(total_sales) * 100.0 /
        SUM(SUM(total_sales)) OVER (),
        2
    ) AS sales_contribution_percentage

FROM customer_analysis

GROUP BY customer_type
ORDER BY total_sales DESC;

WITH customer_order_count AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_item_order_count AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS orders_with_items
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_item oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
)

SELECT
    coc.customer_unique_id,
    coc.total_orders,
    cioc.orders_with_items,
    coc.total_orders - cioc.orders_with_items
        AS orders_without_items
FROM customer_order_count coc
JOIN customer_item_order_count cioc
    ON coc.customer_unique_id = cioc.customer_unique_id
WHERE coc.total_orders > 1
  AND cioc.orders_with_items = 1;



---------Purchase Frequency Analysis-------------

with perchase_frequency as
(select
c.customer_unique_id,
count(distinct(o.order_id)) as total_orders_per_customer
from customers c join orders o
on c.customer_id = o.customer_id
group by customer_unique_id
order by total_orders_per_customer desc)

select total_orders_per_customer,
count(distinct(customer_unique_id)) as num_of_customers,
sum(count(distinct(customer_unique_id))) over() as total_customer,
round((count(distinct(customer_unique_id)))*100.0/ 
sum(count(distinct(customer_unique_id))) over(),3) as customer_percentage
from perchase_frequency
group by total_orders_per_customer
order by total_orders_per_customer desc;



WITH customer_frequency AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders_per_customer
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_sales AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS total_customer_sales
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_item oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
),

frequency_sales AS (
    SELECT
        cf.total_orders_per_customer,
        COUNT(DISTINCT cf.customer_unique_id) AS num_of_customers,
        SUM(cs.total_customer_sales) AS total_sales,
        SUM(cs.total_customer_sales) /
            COUNT(DISTINCT cf.customer_unique_id) AS avg_sales_per_customer
    FROM customer_frequency cf
    JOIN customer_sales cs
        ON cf.customer_unique_id = cs.customer_unique_id
    GROUP BY cf.total_orders_per_customer
)

SELECT
    total_orders_per_customer,
    num_of_customers,
    ROUND(total_sales::numeric, 2) AS total_sales,
    ROUND(avg_sales_per_customer::numeric, 2) AS avg_sales_per_customer,
    ROUND(
        total_sales * 100.0 / SUM(total_sales) OVER(),
        2
    ) AS sales_contribution_percentage
FROM frequency_sales
ORDER BY total_orders_per_customer DESC;


--------==========Module 2A – Cohort Analysis==============------------


---------Customer Acquisition Month-------------

ALTER TABLE orders
ALTER COLUMN order_purchase_timestamp TYPE DATE,
ALTER COLUMN order_approved_at TYPE DATE,
ALTER COLUMN order_delivered_carrier_date TYPE DATE,
ALTER COLUMN order_delivered_customer_date TYPE DATE,
ALTER COLUMN order_estimated_delivery_date TYPE DATE;

SELECT
    c.customer_unique_id,
    MIN(o.order_purchase_timestamp) AS first_purchase_date,
    DATE_TRUNC(
        'month',
        MIN(o.order_purchase_timestamp)
    ):: date AS cohort_month
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_unique_id
ORDER BY
    cohort_month;


WITH customer_cohort AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_purchase_date,
        DATE_TRUNC(
            'month',
            MIN(o.order_purchase_timestamp)
        )::DATE AS cohort_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)

SELECT
    cohort_month,
    COUNT(DISTINCT customer_unique_id) AS total_new_customers
FROM customer_cohort
GROUP BY cohort_month
ORDER BY cohort_month;


WITH customer_cohort AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_purchase_date,
        DATE_TRUNC(
            'month',
            MIN(o.order_purchase_timestamp)
        )::DATE AS cohort_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_activity AS (
    SELECT DISTINCT
        c.customer_unique_id,
        cc.cohort_month,
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::DATE AS activity_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN customer_cohort cc
        ON c.customer_unique_id = cc.customer_unique_id
)

SELECT
    customer_unique_id,
    cohort_month,
    activity_month
FROM customer_activity
ORDER BY
    cohort_month,
    customer_unique_id,
    activity_month;


WITH customer_cohort AS (
    SELECT
        c.customer_unique_id,
        DATE_TRUNC(
            'month',
            MIN(o.order_purchase_timestamp)
        )::DATE AS cohort_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_activity AS (
    SELECT DISTINCT
        c.customer_unique_id,
        cc.cohort_month,
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::DATE AS activity_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN customer_cohort cc
        ON c.customer_unique_id = cc.customer_unique_id
)

SELECT
    customer_unique_id,
    cohort_month,
    activity_month,
    (
        (EXTRACT(YEAR FROM activity_month) -
         EXTRACT(YEAR FROM cohort_month)) * 12
        +
        (EXTRACT(MONTH FROM activity_month) -
         EXTRACT(MONTH FROM cohort_month))
    ) AS cohort_index
FROM customer_activity
ORDER BY cohort_month, cohort_index;


WITH customer_cohort AS (
    SELECT
        c.customer_unique_id,
        DATE_TRUNC(
            'month',
            MIN(o.order_purchase_timestamp)
        )::DATE AS cohort_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_activity AS (
    SELECT DISTINCT
        c.customer_unique_id,
        cc.cohort_month,
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::DATE AS activity_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN customer_cohort cc
        ON c.customer_unique_id = cc.customer_unique_id
),

cohort_index AS (
    SELECT
        customer_unique_id,
        cohort_month,
        activity_month,
        (
            (EXTRACT(YEAR FROM activity_month) -
             EXTRACT(YEAR FROM cohort_month)) * 12
            +
            (EXTRACT(MONTH FROM activity_month) -
             EXTRACT(MONTH FROM cohort_month))
        ) AS cohort_index
    FROM customer_activity
)

SELECT
    cohort_month,
    cohort_index,
    COUNT(DISTINCT customer_unique_id) AS active_customers
FROM cohort_index
GROUP BY cohort_month, cohort_index
ORDER BY cohort_month, cohort_index;


WITH customer_cohort AS (
    SELECT
        c.customer_unique_id,
        DATE_TRUNC(
            'month',
            MIN(o.order_purchase_timestamp)
        )::DATE AS cohort_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_activity AS (
    SELECT DISTINCT
        c.customer_unique_id,
        cc.cohort_month,
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        )::DATE AS activity_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN customer_cohort cc
        ON c.customer_unique_id = cc.customer_unique_id
),

cohort_index AS (
    SELECT
        customer_unique_id,
        cohort_month,
        (
            (EXTRACT(YEAR FROM activity_month) -
             EXTRACT(YEAR FROM cohort_month)) * 12
            +
            (EXTRACT(MONTH FROM activity_month) -
             EXTRACT(MONTH FROM cohort_month))
        ) AS cohort_index
    FROM customer_activity
),

cohort_size AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_unique_id) AS total_customers
    FROM customer_cohort
    GROUP BY cohort_month
),

retention AS (
    SELECT
        cohort_month,
        cohort_index,
        COUNT(DISTINCT customer_unique_id) AS active_customers
    FROM cohort_index
    GROUP BY cohort_month, cohort_index
)

SELECT
    r.cohort_month,
    r.cohort_index,
    cs.total_customers,
    r.active_customers,
    ROUND(
        r.active_customers * 100.0 /
        cs.total_customers,
        2
    ) AS retention_percentage
FROM retention r
JOIN cohort_size cs
    ON r.cohort_month = cs.cohort_month
ORDER BY r.cohort_month, r.cohort_index;






WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp, o.order_id
        ) AS purchase_number
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
),

repurchase_time AS (
    SELECT
        customer_unique_id,
        MAX(CASE WHEN purchase_number = 1
            THEN order_purchase_timestamp END) AS first_purchase,
        MAX(CASE WHEN purchase_number = 2
            THEN order_purchase_timestamp END) AS second_purchase
    FROM customer_orders
    GROUP BY customer_unique_id
    HAVING COUNT(*) >= 2
)

SELECT
    CASE
        WHEN second_purchase::date - first_purchase::date <= 30
            THEN '0-30 days'
        WHEN second_purchase::date - first_purchase::date <= 60
            THEN '31-60 days'
        WHEN second_purchase::date - first_purchase::date <= 90
            THEN '61-90 days'
        WHEN second_purchase::date - first_purchase::date <= 180
            THEN '91-180 days'
        ELSE 'Above 180 days'
    END AS repurchase_interval,
    COUNT(*) AS total_customers
FROM repurchase_time
GROUP BY 1
ORDER BY MIN(second_purchase::date - first_purchase::date);



----------===========Customer-level RFM base========------------

SELECT
    c.customer_unique_id,
    MAX(o.order_purchase_timestamp) AS last_purchase_date,
    COUNT(DISTINCT o.order_id) AS frequency,
    ROUND(SUM(oi.price)::numeric, 2) AS monetary

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

JOIN order_item oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY
    c.customer_unique_id

ORDER BY
    monetary DESC;



WITH rfm_base AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(DISTINCT o.order_id) AS frequency,
        ROUND(SUM(oi.price)::numeric, 2) AS monetary

    FROM orders o

    JOIN customers c
        ON o.customer_id = c.customer_id

    JOIN order_item oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
)

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(*) - COUNT(DISTINCT customer_unique_id) AS duplicate_rows,
    COUNT(*) FILTER (WHERE last_purchase_date IS NULL) AS null_recency_dates,
    COUNT(*) FILTER (WHERE frequency IS NULL OR frequency < 1) AS invalid_frequency,
    COUNT(*) FILTER (WHERE monetary IS NULL OR monetary <= 0) AS invalid_monetary

FROM rfm_base;



WITH reference_date AS (
    SELECT
        MAX(order_purchase_timestamp) + 1 AS analysis_date
    FROM orders
    WHERE order_status = 'delivered'
),

rfm_base AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(DISTINCT o.order_id) AS frequency,
        ROUND(SUM(oi.price)::numeric, 2) AS monetary

    FROM orders o

    JOIN customers c
        ON o.customer_id = c.customer_id

    JOIN order_item oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
)

SELECT
    r.customer_unique_id,
    d.analysis_date AS reference_date,
    r.last_purchase_date,
    (d.analysis_date - r.last_purchase_date) AS recency,
    r.frequency,
    r.monetary

FROM rfm_base r
CROSS JOIN reference_date d

ORDER BY recency ASC;



WITH rfm_base AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_item oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

reference_date AS (
    SELECT MAX(order_purchase_timestamp) + 1 AS analysis_date
    FROM orders
    WHERE order_status = 'delivered'
)

SELECT
    MIN(d.analysis_date - r.last_purchase_date) AS minimum_recency,
    MAX(d.analysis_date - r.last_purchase_date) AS maximum_recency,
    ROUND(AVG(d.analysis_date - r.last_purchase_date)::numeric, 2) AS average_recency,
    PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY d.analysis_date - r.last_purchase_date) AS median_recency
FROM rfm_base r
CROSS JOIN reference_date d;



WITH rfm_base AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(DISTINCT o.order_id) AS frequency,
        ROUND(SUM(oi.price)::numeric, 2) AS monetary
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_item oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

reference_date AS (
    SELECT MAX(order_purchase_timestamp) + 1 AS analysis_date
    FROM orders
    WHERE order_status = 'delivered'
),

rfm_metrics AS (
    SELECT
        r.customer_unique_id,
        d.analysis_date - r.last_purchase_date AS recency,
        r.frequency,
        r.monetary
    FROM rfm_base r
    CROSS JOIN reference_date d
),

rfm_percentiles AS (
    SELECT
        *,
        CUME_DIST() OVER (ORDER BY recency ASC) AS r_percentile,
        CUME_DIST() OVER (ORDER BY frequency DESC) AS f_percentile,
        CUME_DIST() OVER (ORDER BY monetary DESC) AS m_percentile
    FROM rfm_metrics
),

rfm_scored AS (
    SELECT
        customer_unique_id,
        CASE
            WHEN r_percentile <= 0.20 THEN 5
            WHEN r_percentile <= 0.40 THEN 4
            WHEN r_percentile <= 0.60 THEN 3
            WHEN r_percentile <= 0.80 THEN 2
            ELSE 1
        END AS r_score,

        CASE
            WHEN f_percentile <= 0.20 THEN 5
            WHEN f_percentile <= 0.40 THEN 4
            WHEN f_percentile <= 0.60 THEN 3
            WHEN f_percentile <= 0.80 THEN 2
            ELSE 1
        END AS f_score,

        CASE
            WHEN m_percentile <= 0.20 THEN 5
            WHEN m_percentile <= 0.40 THEN 4
            WHEN m_percentile <= 0.60 THEN 3
            WHEN m_percentile <= 0.80 THEN 2
            ELSE 1
        END AS m_score
    FROM rfm_percentiles
)

SELECT
    'Recency' AS rfm_dimension,
    r_score AS score,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage
FROM rfm_scored
GROUP BY r_score

UNION ALL

SELECT
    'Frequency',
    f_score,
    COUNT(*),
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    )
FROM rfm_scored
GROUP BY f_score

UNION ALL

SELECT
    'Monetary',
    m_score,
    COUNT(*),
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    )
FROM rfm_scored
GROUP BY m_score

ORDER BY rfm_dimension, score DESC;


------Create customer segments-------


----Customer segment	 RFM condition	           Business meaning
----Champions	         R ≥ 4, F = 5, M ≥ 4	   Recent, repeat and high-spending customers
----Loyal Customers	     R ≥ 3, F = 5	           Repeat customers who remain reasonably active
----At Risk	             R ≤ 2, F = 5	           Repeat customers who have not purchased recently
----Promising	         R ≥ 4, F = 1, M ≥ 4	   Recent one-time customers with high spending
----Recent Customers	 R ≥ 4, F = 1, M ≤ 3	   Recent one-time customers with lower or moderate spending
----Needs Attention	     R = 3, F = 1	           One-time customers with moderate recency
----Hibernating        	 R ≤ 2, F = 1, M ≤ 3	   Older one-time customers with lower spending
----High-Value Inactive	 R ≤ 2, F = 1, M ≥ 4	   Older one-time customers with high spending


WITH rfm_base AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(DISTINCT o.order_id) AS frequency,
        ROUND(SUM(oi.price)::numeric, 2) AS monetary
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_item oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

reference_date AS (
    SELECT MAX(order_purchase_timestamp) + 1 AS analysis_date
    FROM orders
    WHERE order_status = 'delivered'
),

rfm_metrics AS (
    SELECT
        r.customer_unique_id,
        d.analysis_date - r.last_purchase_date AS recency,
        r.frequency,
        r.monetary
    FROM rfm_base r
    CROSS JOIN reference_date d
),

rfm_percentiles AS (
    SELECT *,
        CUME_DIST() OVER (ORDER BY recency ASC) AS rp,
        CUME_DIST() OVER (ORDER BY frequency DESC) AS fp,
        CUME_DIST() OVER (ORDER BY monetary DESC) AS mp
    FROM rfm_metrics
),

rfm_scored AS (
    SELECT
        customer_unique_id,
        recency,
        frequency,
        monetary,

        CASE
            WHEN rp <= 0.20 THEN 5
            WHEN rp <= 0.40 THEN 4
            WHEN rp <= 0.60 THEN 3
            WHEN rp <= 0.80 THEN 2
            ELSE 1
        END AS r_score,

        CASE
            WHEN fp <= 0.20 THEN 5
            WHEN fp <= 0.40 THEN 4
            WHEN fp <= 0.60 THEN 3
            WHEN fp <= 0.80 THEN 2
            ELSE 1
        END AS f_score,

        CASE
            WHEN mp <= 0.20 THEN 5
            WHEN mp <= 0.40 THEN 4
            WHEN mp <= 0.60 THEN 3
            WHEN mp <= 0.80 THEN 2
            ELSE 1
        END AS m_score
    FROM rfm_percentiles
),

customer_segments AS (
    SELECT *,
        CASE
            WHEN r_score >= 4 AND f_score = 5 AND m_score >= 4
                THEN 'Champions'

            WHEN r_score >= 3 AND f_score = 5
                THEN 'Loyal Customers'

            WHEN r_score <= 2 AND f_score = 5
                THEN 'At Risk'

            WHEN r_score >= 4 AND f_score = 1 AND m_score >= 4
                THEN 'Promising'

            WHEN r_score >= 4 AND f_score = 1 AND m_score <= 3
                THEN 'Recent Customers'

            WHEN r_score = 3 AND f_score = 1
                THEN 'Needs Attention'

            WHEN r_score <= 2 AND f_score = 1 AND m_score >= 4
                THEN 'High-Value Inactive'

            ELSE 'Hibernating'
        END AS customer_segment
    FROM rfm_scored
)

SELECT
    customer_segment,
    COUNT(*) AS customer_count,

    ROUND(AVG(recency), 2) AS average_recency_days,

    ROUND(AVG(frequency), 2) AS average_frequency,

    ROUND(AVG(monetary), 2) AS average_customer_value,

    ROUND(SUM(monetary), 2) AS total_customer_value

FROM customer_segments

GROUP BY customer_segment

ORDER BY average_customer_value DESC;



----------============Geographical Performance Analysis===========----------


select * from orders;

--------------------------------------------------------------------------
with geo_percentage_contribution as
(select c.customer_state ,
       count(distinct(c.customer_unique_id)) as num_of_customer,
	   sum(oi.price) as total_sales_per_state,
	   sum (sum(oi.price)) over() as overall_sales
	   from customers c join orders o
	   on c.customer_id = o.customer_id
	   join order_item oi
	   on o.order_id = oi.order_id
	   where order_status ='delivered'
	   group by c.customer_state),
	   
overall_customer as(
select
       count(distinct(c.customer_unique_id)) as total_customer
	   from customers c join orders o
	   on c.customer_id = o.customer_id
	   join order_item oi
	   on o.order_id = oi.order_id
	   where order_status ='delivered'
)

select customer_state,
       num_of_customer,
	   total_customer,
	   (num_of_customer*100.0 / oc.total_customer) as cust_percentage_contri,
	   total_sales_per_state,
	   overall_sales,
	   (total_sales_per_state*100.0 / overall_sales) as sales_percentage_contri
	   from geo_percentage_contribution g
	   cross join overall_customer oc
	   order by sales_percentage_contri desc;
	   
-----------------------------------------------------------	   

select c.customer_state ,
	   sum(oi.price) as total_sales_per_state,
	   count(distinct(o.order_id)) as num_of_order,
	   sum(oi.price)/ count(distinct(o.order_id)) as AOV
	   from customers c join orders o
	   on c.customer_id = o.customer_id
	   join order_item oi
	   on o.order_id = oi.order_id
	   where order_status ='delivered'
	   group by c.customer_state
	   order by AOV desc;

---------------------------------------------------

with geo_percentage_contribution as
(select c.customer_state ,
       count(distinct(c.customer_unique_id)) as num_of_customer,
	   sum(oi.price) as total_sales_per_state,
	   count(distinct(o.order_id)) as num_of_order,
	   sum(oi.price)/ count(distinct(o.order_id)) as AOV,
	   sum (sum(oi.price)) over() as overall_sales
	   from customers c join orders o
	   on c.customer_id = o.customer_id
	   join order_item oi
	   on o.order_id = oi.order_id
	   where order_status ='delivered'
	   group by c.customer_state),
	   
overall_customer as(
select
       count(distinct(c.customer_unique_id)) as total_customer
	   from customers c join orders o
	   on c.customer_id = o.customer_id
	   join order_item oi
	   on o.order_id = oi.order_id
	   where order_status ='delivered'
),

overall_AOV AS (
SELECT sum(oi.price)/ count(distinct(o.order_id)) as Avg_ov
from customers c join orders o
	   on c.customer_id = o.customer_id
	   join order_item oi
	   on o.order_id = oi.order_id
	   where order_status ='delivered'
)

select customer_state,
       num_of_customer,
	   total_customer,
	   total_sales_per_state,
	   overall_sales,
	   num_of_order,
	   AOV,
	   oa.Avg_ov,
	   aov - oa.avg_ov as diff_btw_aov_overall_aov,
	   (total_sales_per_state*100.0 / overall_sales) as sales_percentage_contri,
	   (num_of_customer*100.0 / oc.total_customer) as cust_percentage_contri,
	   (total_sales_per_state*100.0 / overall_sales)-(num_of_customer*100.0 / oc.total_customer)
	    as diff_btw_cust_sales_per
	   from geo_percentage_contribution g
	   cross join overall_customer oc
	   CROSS JOIN overall_AOV oa
	   order by diff_btw_cust_sales_per desc;	


------=======Order, Delivery & Customer Experience Analysis=======--------



select
 order_status,
 count(distinct(order_id)) as num_of_orders,
 sum(count(distinct(order_id))) over() as total_orders,
 round(count(distinct(order_id))*100.0 / sum(count(distinct(order_id))) over(),2)
 as percentage_contribution
 from orders
 group by order_status
 order by num_of_orders;

----------------------------------------------------------


with cancel_unavail_rate as
(select 
    count(distinct(order_id)) as total_orders,
	count(case order_status
	    when 'canceled' then 1
		end) as cancelled_orders,
		
    count(case order_status
	    when 'unavailable' then 1
		end) as Unavailable_orders
	from orders)
select total_orders,
cancelled_orders,
unavailable_orders,
cancelled_orders*100.0/ total_orders as cancelation_rate,
unavailable_orders * 100.0 / total_orders as unavailable_rate,
(cancelled_orders+ unavailable_orders)*100.0 / total_orders as combine_rate
from cancel_unavail_rate;
	
----------------------------------------------------------------------

select * from orders;

select count(distinct(order_id)) as total_orders,
avg(order_delivered_customer_date-order_purchase_timestamp) 
as agg_interval,
min(order_delivered_customer_date-order_purchase_timestamp)
as min_interval,
max(order_delivered_customer_date-order_purchase_timestamp)
as max_interval,
PERCENTILE_CONT(0.5)
WITHIN GROUP (
    ORDER BY (order_delivered_customer_date - order_purchase_timestamp)
) AS median_delivery_days
from orders
where order_status= 'delivered';

-----------------------------------------------------------

select count(distinct(order_id)) as total_orders,
count(case 
when order_delivered_customer_date< order_estimated_delivery_date then
1
end) as early_delivery,
count(case 
when order_delivered_customer_date= order_estimated_delivery_date then
1
end) as on_time_delivery,
count(case 
when order_delivered_customer_date> order_estimated_delivery_date then
1
end) as late_delivery,
(count(case 
when order_delivered_customer_date> order_estimated_delivery_date then
1
end))*100.0/ count(distinct(order_id)) as late_perc_cortibution
from orders
where order_status= 'delivered';

------------------------------------------------------------------

select
count(distinct(order_id)) as late_orders,
avg (order_delivered_customer_date-order_estimated_delivery_date),
min(order_delivered_customer_date-order_estimated_delivery_date),
max(order_delivered_customer_date-order_estimated_delivery_date),
PERCENTILE_CONT(0.5)
WITHIN GROUP(
ORDER BY((order_delivered_customer_date-order_estimated_delivery_date)))
AS Medium_delay
from orders
where order_status= 'delivered' 
and order_delivered_customer_date>order_estimated_delivery_date;

-----------------------------------------------------------------------

SELECT * FROM ORDER_ITEM;
SELECT count(distinct(oi.order_id)) as total_orders,
sum(oi.price) as total_sales,
sum(freight_value) as total_freight,
sum(freight_value)/ count(distinct(oi.order_id)) as avg_freight,
sum(price)/ count(distinct(oi.order_id)) as avg_product_sales_per_order,
min(freight_value) as min_freight,
max(freight_value) as max_freight,
sum(freight_value)/ sum(price)*100.0 as freight_to_price_ratio
from order_item oi join orders o
 on oi.order_id = o.order_id
 where order_status= 'delivered';

----------------------------------------------------------------


SELECT
    CASE
        WHEN o.order_delivered_customer_date < o.order_estimated_delivery_date
            THEN 'Early'
        WHEN o.order_delivered_customer_date = o.order_estimated_delivery_date
            THEN 'On-time'
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 'Late'
    END AS delivery_category,

    COUNT(DISTINCT o.order_id) AS total_orders_reviewed,

    ROUND(AVG(r.review_score), 2) AS avg_review_score,

    COUNT(DISTINCT CASE
        WHEN r.review_score IN (1, 2)
        THEN o.order_id
    END) AS low_rating_orders,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN r.review_score IN (1, 2)
            THEN o.order_id
        END) * 100.0 /
        COUNT(DISTINCT o.order_id),
        2
    ) AS low_rating_percentage

FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND r.review_score IS NOT NULL

GROUP BY delivery_category
ORDER BY delivery_category;

SELECT
    COUNT(*) AS total_review_records,
    COUNT(DISTINCT order_id) AS unique_reviewed_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS extra_review_records
FROM reviews;


---------==========Payment & Transaction Analysis=======---------------

select * from payments;

select payment_type, count(payment_value) as total_transection,
round(count(payment_value)*100.0/ (sum(count(payment_value)) over()),2)
as percentage_conrtibusion
from payments
group by payment_type
order by total_transection desc;


select payment_type,
count(payment_value) as total_transection,
round(count(payment_value)*100.0/ (sum(count(payment_value)) over()),2)
as percentage_conrtibusion_tran,
sum(payment_value) as total_payment_value,
round(sum(payment_value)*100.0/ (sum(sum(payment_value)) over()),2)
as percentage_conrtibusion_paym
from payments
group by payment_type
order by total_payment_value desc;

select * from payments;


SELECT
    payment_type,
    payment_installments,

    COUNT(*) AS total_transactions,

    ROUND(SUM(payment_value)::numeric, 2) AS total_payment_value,

    -- Transaction percentage within each payment method
    ROUND(
        COUNT(*) * 100.0 /
        NULLIF(
            SUM(COUNT(*)) OVER (PARTITION BY payment_type),
            0
        ), 2
    ) AS transaction_percentage,

    -- Payment value percentage within each payment method
    ROUND(
        SUM(payment_value) * 100.0 /
        NULLIF(
            SUM(SUM(payment_value)) OVER (PARTITION BY payment_type),
            0
        ), 2
    ) AS payment_value_percentage

FROM payments

GROUP BY
    payment_type,
    payment_installments

ORDER BY
    payment_type,
    payment_installments;

---------------------------------------------------------------



SELECT
    payment_type,

    COUNT(*) AS total_transactions,

    ROUND(SUM(payment_value)::numeric, 2)
        AS total_payment_value,

    ROUND(AVG(payment_value)::numeric, 2)
        AS avg_payment_value,

    ROUND(MIN(payment_value)::numeric, 2)
        AS min_payment_value,

    ROUND(MAX(payment_value)::numeric, 2)
        AS max_payment_value

FROM payments

GROUP BY payment_type

ORDER BY avg_payment_value DESC;




WITH order_value AS (
    SELECT
        order_id,
        SUM(price) AS order_value
    FROM order_item
    GROUP BY order_id
),

order_category AS (
    SELECT
        order_id,
        order_value,
        CASE
            WHEN order_value < 100 THEN 'Low Value'
            WHEN order_value <= 500 THEN 'Medium Value'
            ELSE 'High Value'
        END AS value_category
    FROM order_value
)

SELECT
    oc.value_category,
    p.payment_type,
    COUNT(DISTINCT oc.order_id) AS total_orders,
    SUM(p.payment_value) AS total_payment_value

FROM order_category oc
JOIN payments p
    ON oc.order_id = p.order_id

GROUP BY
    oc.value_category,
    p.payment_type

ORDER BY
    oc.value_category,
    total_orders DESC;
-----------------------------------------------------------------------


WITH order_value AS (
    SELECT
        order_id,
        SUM(price) AS total_product_value
    FROM order_item
    GROUP BY order_id
),

payment_value AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment_value
    FROM payments
    GROUP BY order_id
),

reconciliation AS (
    SELECT
        ov.order_id,
        ov.total_product_value,
        COALESCE(pv.total_payment_value, 0) AS total_payment_value,

        COALESCE(pv.total_payment_value, 0)
            - ov.total_product_value AS payment_difference

    FROM order_value ov
    LEFT JOIN payment_value pv
        ON ov.order_id = pv.order_id
)

SELECT
    order_id,
    ROUND(total_product_value::numeric, 2) AS total_product_value,
    ROUND(total_payment_value::numeric, 2) AS total_payment_value,
    ROUND(payment_difference::numeric, 2) AS payment_difference,

    CASE
        WHEN ABS(payment_difference) <= 0.01
            THEN 'Matched'
        WHEN payment_difference > 0.01
            THEN 'Higher Payment'
        ELSE 'Lower Payment'
    END AS reconciliation_status

FROM reconciliation

ORDER BY ABS(payment_difference) DESC;




WITH order_value AS (
    SELECT order_id, SUM(price) AS product_value
    FROM order_item
    GROUP BY order_id
),

payment_value AS (
    SELECT order_id, SUM(payment_value) AS payment_value
    FROM payments
    GROUP BY order_id
),

reconciliation AS (
    SELECT
        ov.order_id,
        ov.product_value,
        COALESCE(pv.payment_value, 0) AS payment_value
    FROM order_value ov
    LEFT JOIN payment_value pv
        ON ov.order_id = pv.order_id
)

SELECT
    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE ABS(payment_value - product_value) <= 0.01
    ) AS matched_orders,

    COUNT(*) FILTER (
        WHERE payment_value - product_value > 0.01
    ) AS higher_payment_orders,

    COUNT(*) FILTER (
        WHERE payment_value - product_value < -0.01
    ) AS lower_payment_orders

FROM reconciliation;

WITH order_value AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS total_order_value
    FROM order_item
    GROUP BY order_id
),
payment_value AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment_value
    FROM payments
    GROUP BY order_id
),
reconciliation AS (
    SELECT
        ov.order_id,
        ov.total_order_value,
        COALESCE(pv.total_payment_value, 0) AS total_payment_value
    FROM order_value ov
    LEFT JOIN payment_value pv
        ON ov.order_id = pv.order_id
)
SELECT
    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE ABS(total_payment_value - total_order_value) <= 0.01
    ) AS matched_orders,

    COUNT(*) FILTER (
        WHERE total_payment_value - total_order_value > 0.01
    ) AS higher_payment_orders,

    COUNT(*) FILTER (
        WHERE total_payment_value - total_order_value < -0.01
    ) AS lower_payment_orders

FROM reconciliation;

-------------------------------------------------------------------------

------------===========Advanced Product & Marketplace Analysis==========--------

---------------------------------------------------------------------------


select p.product_id,
product_category_name_english,
sum(oi.price) as total_product_sales,
count (*) as unit_sold,
COUNT(DISTINCT o.order_id) as distinct_order,
avg(oi.price) as avg_price
from orders o join order_item oi 
on o.order_id= oi.order_id 
join products p on
oi.product_id = p.product_id
where order_status= 'delivered'
group by p.product_id, product_category_name_english
order by total_product_sales desc
limit 20;

-----------------------------------------------------------------

WITH product_sales AS (
    SELECT
        oi.product_id,
        SUM(oi.price) AS total_product_sales
    FROM order_item oi
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.product_id
),

ranked_products AS (
    SELECT
        product_id,
        total_product_sales,

        ROW_NUMBER() OVER (
            ORDER BY total_product_sales DESC
        ) AS product_rank,

        SUM(total_product_sales) OVER (
            ORDER BY total_product_sales DESC, product_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_sales,

        SUM(total_product_sales) OVER () AS overall_sales,

        COUNT(*) OVER () AS total_products

    FROM product_sales
)

SELECT
    product_id,
    product_rank,
    ROUND(total_product_sales::numeric, 2) AS product_sales,

    ROUND(cumulative_sales::numeric, 2) AS cumulative_sales,

    ROUND(
        (cumulative_sales / overall_sales * 100)::numeric,
        2
    ) AS cumulative_sales_percentage,

    ROUND(
        (product_rank::numeric / total_products * 100),
        2
    ) AS product_rank_percentage

FROM ranked_products
ORDER BY product_rank;

WITH product_sales AS (
    SELECT
        oi.product_id,
        SUM(oi.price) AS total_product_sales
    FROM order_item oi
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.product_id
),

ranked_products AS (
    SELECT
        product_id,
        total_product_sales,

        ROW_NUMBER() OVER (
            ORDER BY total_product_sales DESC
        ) AS product_rank,

        COUNT(*) OVER () AS total_products,

        SUM(total_product_sales) OVER () AS overall_sales

    FROM product_sales
)

SELECT
    COUNT(*) AS total_products,

    ROUND(MAX(overall_sales)::numeric, 2) AS total_sales,

    ROUND(
        SUM(total_product_sales) FILTER (WHERE product_rank <= 10)
        / MAX(overall_sales) * 100, 2
    ) AS top_10_products_percentage,

    ROUND(
        SUM(total_product_sales) FILTER (WHERE product_rank <= 50)
        / MAX(overall_sales) * 100, 2
    ) AS top_50_products_percentage,

    ROUND(
        SUM(total_product_sales) FILTER (WHERE product_rank <= 100)
        / MAX(overall_sales) * 100, 2
    ) AS top_100_products_percentage,

    ROUND(
        SUM(total_product_sales) FILTER (
            WHERE product_rank <= CEIL(total_products * 0.10)
        ) / MAX(overall_sales) * 100, 2
    ) AS top_10_percent_products_sales_share

FROM ranked_products;


SELECT
    p.product_category_name_english,

    COUNT(*) AS total_units_sold,

    COUNT(DISTINCT oi.product_id) AS distinct_products,

    ROUND(SUM(oi.price)::numeric, 2) AS total_product_sales,

    ROUND(AVG(oi.price)::numeric, 2) AS avg_selling_price,

    ROUND(MIN(oi.price)::numeric, 2) AS min_selling_price,

    ROUND(MAX(oi.price)::numeric, 2) AS max_selling_price

FROM order_item oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status = 'delivered'

GROUP BY p.product_category_name_english

ORDER BY avg_selling_price DESC;


----------------------------------------------------------------------
-----Seller-Product Contribution-----

SELECT
    oi.seller_id,

    COUNT(*) AS total_units_sold,

    COUNT(DISTINCT oi.product_id) AS distinct_products_sold,

    COUNT(DISTINCT oi.order_id) AS distinct_orders,

    ROUND(SUM(oi.price)::numeric, 2) AS total_product_sales,

    ROUND(AVG(oi.price)::numeric, 2) AS avg_selling_price

FROM order_item oi

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY oi.seller_id

ORDER BY total_product_sales DESC

LIMIT 20;

-----------------------------------------------------------------------
----- Product and Seller Dependency Analysis-----

WITH seller_sales AS (
    SELECT
        oi.seller_id,
        SUM(oi.price) AS total_product_sales
    FROM order_item oi
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
),

ranked_sellers AS (
    SELECT
        seller_id,
        total_product_sales,

        ROW_NUMBER() OVER (
            ORDER BY total_product_sales DESC, seller_id
        ) AS seller_rank,

        SUM(total_product_sales) OVER (
            ORDER BY total_product_sales DESC, seller_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_sales,

        SUM(total_product_sales) OVER () AS overall_sales,

        COUNT(*) OVER () AS total_sellers

    FROM seller_sales
)

SELECT
    seller_id,
    seller_rank,

    ROUND(total_product_sales::numeric, 2) AS seller_sales,

    ROUND(cumulative_sales::numeric, 2) AS cumulative_sales,

    ROUND(
        (cumulative_sales / overall_sales * 100)::numeric, 2
    ) AS cumulative_sales_percentage,

    ROUND(
        (seller_rank::numeric / total_sellers * 100), 2
    ) AS seller_rank_percentage

FROM ranked_sellers
ORDER BY seller_rank;


WITH seller_sales AS (
    SELECT
        oi.seller_id,
        SUM(oi.price) AS total_product_sales
    FROM order_item oi
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
),

ranked_sellers AS (
    SELECT
        seller_id,
        total_product_sales,

        ROW_NUMBER() OVER (
            ORDER BY total_product_sales DESC, seller_id
        ) AS seller_rank,

        COUNT(*) OVER () AS total_sellers,

        SUM(total_product_sales) OVER () AS overall_sales

    FROM seller_sales
)

SELECT
    COUNT(*) AS total_sellers,

    ROUND(MAX(overall_sales)::numeric, 2) AS total_sales,

    ROUND(
        SUM(total_product_sales) FILTER (WHERE seller_rank <= 10)
        / MAX(overall_sales) * 100, 2
    ) AS top_10_sellers_sales_share,

    ROUND(
        SUM(total_product_sales) FILTER (WHERE seller_rank <= 20)
        / MAX(overall_sales) * 100, 2
    ) AS top_20_sellers_sales_share,

    ROUND(
        SUM(total_product_sales) FILTER (WHERE seller_rank <= 50)
        / MAX(overall_sales) * 100, 2
    ) AS top_50_sellers_sales_share,

    MIN(seller_rank) FILTER (
        WHERE cumulative_sales_percentage >= 80
    ) AS sellers_required_for_80_percent_sales

FROM (
    SELECT
        *,
        SUM(total_product_sales) OVER (
            ORDER BY total_product_sales DESC, seller_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) / SUM(total_product_sales) OVER () * 100
            AS cumulative_sales_percentage
    FROM ranked_sellers
) ;

-----------------------------------------------------------------------
-------Product Availability & Catalogue Coverage-----

WITH delivered_products AS (
    SELECT DISTINCT
        oi.product_id
    FROM order_item oi
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
)

SELECT
    COUNT(p.product_id) AS total_catalogue_products,

    COUNT(dp.product_id) AS products_with_delivered_sales,

    COUNT(p.product_id) - COUNT(dp.product_id)
        AS products_without_delivered_sales,

    ROUND(
        COUNT(dp.product_id)::NUMERIC
        / NULLIF(COUNT(p.product_id), 0) * 100,
        2
    ) AS catalogue_coverage_percentage,

    ROUND(
        (COUNT(p.product_id) - COUNT(dp.product_id))::NUMERIC
        / NULLIF(COUNT(p.product_id), 0) * 100,
        2
    ) AS no_delivered_sales_percentage

FROM products p
LEFT JOIN delivered_products dp
    ON p.product_id = dp.product_id;


WITH delivered_products AS (
    SELECT DISTINCT
        oi.product_id
    FROM order_item oi
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
)

SELECT
    COALESCE(
        ct.product_category_name_english,
        CASE
            WHEN p.product_category_name IS NULL THEN 'Unclassified'
            ELSE 'Untranslated'
        END
    ) AS product_category,

    COUNT(DISTINCT p.product_id) AS total_catalogue_products,

    COUNT(DISTINCT dp.product_id) AS products_with_delivered_sales,

    COUNT(DISTINCT p.product_id)
        - COUNT(DISTINCT dp.product_id)
        AS products_without_delivered_sales,

    ROUND(
        COUNT(DISTINCT dp.product_id)::NUMERIC
        / NULLIF(COUNT(DISTINCT p.product_id), 0) * 100,
        2
    ) AS catalogue_coverage_percentage

FROM products p

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

LEFT JOIN delivered_products dp
    ON p.product_id = dp.product_id

GROUP BY 1
ORDER BY catalogue_coverage_percentage ASC;


-------------------------------------------------------------------------

----------==========Statistical Hypothesis Testing &----------------
----------Customer Satisfaction Driver Analysis==========--------------



---------Delivery Performance vs Customer Satisfaction------------------

SELECT
    o.order_id,

    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    CASE
        WHEN o.order_delivered_customer_date
             < o.order_estimated_delivery_date
            THEN 'Early'

        WHEN o.order_delivered_customer_date
             = o.order_estimated_delivery_date
            THEN 'On-time'

        ELSE 'Late'
    END AS delivery_status,

    r.review_score

FROM orders o

JOIN reviews r
    ON o.order_id = r.order_id

WHERE
    o.order_status = 'delivered'

    AND o.order_delivered_customer_date IS NOT NULL

    AND o.order_estimated_delivery_date IS NOT NULL

    AND r.review_score IS NOT NULL

ORDER BY o.order_purchase_timestamp;

SELECT
    delivery_status,

    COUNT(*) AS total_orders,

    ROUND(AVG(review_score)::NUMERIC, 2)
        AS average_review_score,

    COUNT(*) FILTER (
        WHERE review_score <= 2
    ) AS low_rating_orders,

    ROUND(
        COUNT(*) FILTER (WHERE review_score <= 2)::NUMERIC
        / COUNT(*) * 100,
        2
    ) AS low_rating_percentage

FROM (
    SELECT
        CASE
            WHEN o.order_delivered_customer_date
                 < o.order_estimated_delivery_date
                THEN 'Early'
            WHEN o.order_delivered_customer_date
                 = o.order_estimated_delivery_date
                THEN 'On-time'
            ELSE 'Late'
        END AS delivery_status,

        r.review_score

    FROM orders o

    JOIN reviews r
        ON o.order_id = r.order_id

    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
        AND r.review_score IS NOT NULL
) AS delivery_analysis

GROUP BY delivery_status
ORDER BY delivery_status;




SELECT
    o.order_id,
    CASE
        WHEN o.order_delivered_customer_date < o.order_estimated_delivery_date
            THEN 'Early'
        WHEN o.order_delivered_customer_date = o.order_estimated_delivery_date
            THEN 'On-time'
        ELSE 'Late'
    END AS delivery_status,
    r.review_score
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
WHERE
    o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_estimated_delivery_date IS NOT NULL
    AND r.review_score IS NOT NULL;

---------- Freight Cost vs Customer Satisfaction.---------------


SELECT
    o.order_id,
    f.total_freight,
    r.review_score
FROM orders o
JOIN (
    SELECT
        order_id,
        SUM(freight_value) AS total_freight
    FROM order_item
    GROUP BY order_id
) f
    ON o.order_id = f.order_id
JOIN reviews r
    ON o.order_id = r.order_id
WHERE
    o.order_status = 'delivered'
    AND r.review_score IS NOT NULL;

----------Payment Behaviour vs Customer Satisfaction--------------------

WITH payment_summary AS (
    SELECT
        order_id,
        MAX(payment_installments) AS payment_installments,
        MAX(payment_type) FILTER (
            WHERE payment_sequential = 1
        ) AS primary_payment_method
    FROM payments
    GROUP BY order_id
)

SELECT
    o.order_id,
    p.primary_payment_method,
    p.payment_installments,
    r.review_score
FROM orders o
JOIN payment_summary p
    ON o.order_id = p.order_id
JOIN reviews r
    ON o.order_id = r.order_id
WHERE
    o.order_status = 'delivered'
    AND r.review_score IS NOT NULL
    AND p.primary_payment_method IS NOT NULL
    AND p.payment_installments IS NOT NULL;

------------Order Value vs Customer Satisfaction---------------------

WITH order_value AS (
    SELECT
        order_id,
        SUM(price) AS order_value
    FROM order_item
    GROUP BY order_id
)

SELECT
    ov.order_id,
    ov.order_value,
    r.review_score
FROM order_value ov
JOIN reviews r
    ON ov.order_id = r.order_id
JOIN orders o
    ON ov.order_id = o.order_id
WHERE
    o.order_status = 'delivered'
    AND r.review_score IS NOT NULL;



------- Product Category vs Customer Satisfaction--------------


WITH ranked_order_items AS (
    SELECT
        oi.order_id,
        oi.price,
        COALESCE(
            ct.product_category_name_english,
            'Untranslated'
        ) AS product_category,
        ROW_NUMBER() OVER (
            PARTITION BY oi.order_id
            ORDER BY oi.price DESC, oi.order_item_id
        ) AS item_rank
    FROM order_item oi
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
)

SELECT
    roi.order_id,
    roi.product_category,
    r.review_score
FROM ranked_order_items roi
JOIN reviews r
    ON roi.order_id = r.order_id
JOIN orders o
    ON roi.order_id = o.order_id
WHERE
    roi.item_rank = 1
    AND o.order_status = 'delivered'
    AND r.review_score IS NOT NULL;

-------------Customer Geography vs Customer Satisfaction-------------


SELECT
    o.order_id,
    c.customer_state,
    r.review_score
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN reviews r
    ON o.order_id = r.order_id
WHERE
    o.order_status = 'delivered'
    AND r.review_score IS NOT NULL;*/


SHOW config_file;
SHOW port;