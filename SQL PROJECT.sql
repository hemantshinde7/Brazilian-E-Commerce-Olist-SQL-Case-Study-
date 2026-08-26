-- Task 1 – Revenue & Category Intelligence


-- 1.1 Compute total revenue (sum of price) and total number of orders for each product category (English name). Include only delivered orders.

SELECT product_category_name_english, sum(o.price) as TOTAL_REVENUE , count(o.order_id) as 'TOTAL ORDERS' FROM
products p
join
product_category_name_translation t
on p.product_category_name=t.product_category_name
join
order_items o
on o.product_id=p.product_id
join orders os
on o.order_id = os.order_id
-- where order_status = 'delivered'
group by product_category_name_english
order by TOTAL_REVENUE DESC;

select * from orders;



-- 1.2 For the top 5 categories by revenue, compute month‑over‑month revenue growth rate for the last 12 months (based on order purchase month).


WITH top_category AS (
    SELECT
        pct.product_category_name_english AS category_name,
        ROUND(SUM(oi.price), 2) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    JOIN product_category_name_translation pct
        ON p.product_category_name = pct.product_category_name
    GROUP BY pct.product_category_name_english
    ORDER BY total_revenue DESC
    LIMIT 5
),

monthly_revenue AS (
    SELECT
        pct.product_category_name_english AS category_name,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        ROUND(SUM(oi.price),2) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    JOIN product_category_name_translation pct
        ON p.product_category_name = pct.product_category_name
    JOIN top_category tc
        ON pct.product_category_name_english = tc.category_name
    GROUP BY
        pct.product_category_name_english,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)

SELECT
    category_name,
    order_month,
    revenue,
    LAG(revenue) OVER (
        PARTITION BY category_name
        ORDER BY order_month
    ) AS previous_month_revenue,

    ROUND(
        (
            revenue -
            LAG(revenue) OVER (
                PARTITION BY category_name
                ORDER BY order_month
            )
        ) /
        LAG(revenue) OVER (
            PARTITION BY category_name
            ORDER BY order_month
        ) * 100,
        2
    ) AS mom_growth_rate

FROM monthly_revenue
ORDER BY
    category_name,
    order_month;


 -- 1.3 Identify the top 3 products (by revenue) within each of those top 5 categories.
WITH top_5_categories AS (
    SELECT
        t.product_category_name_english,
        SUM(oi.price) AS total_category_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    JOIN product_category_name_translation t
        ON p.product_category_name = t.product_category_name
    GROUP BY t.product_category_name_english
    ORDER BY total_category_revenue DESC
    LIMIT 5
),

product_revenue AS (
    SELECT
        t.product_category_name_english,
        p.product_id,
        SUM(oi.price) AS product_revenue,
        DENSE_RANK() OVER (
            PARTITION BY t.product_category_name_english
            ORDER BY SUM(oi.price) DESC
        ) AS product_rank
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    JOIN product_category_name_translation t
        ON p.product_category_name = t.product_category_name
      AND t.product_category_name_english IN (
            SELECT product_category_name_english
            FROM top_5_categories
      )
    GROUP BY
        t.product_category_name_english,
        p.product_id
)

SELECT
    product_category_name_english,
    product_id,
    product_revenue,
    product_rank
FROM product_revenue
WHERE product_rank <= 3
ORDER BY
    product_category_name_english,
    product_rank,
    product_revenue DESC;

-- 1.4 For each of those products, calculate the average review score and the percentage of orders that had a review score ≤ 3.





-- Task 2 – RFM Customer Segmentation

/*Build an RFM model for all customers with delivered orders. Use 2018-10-17 as the “current date” for recency calculation.
🔹 Recency = days since last order. Frequency = total orders. Monetary = total price sum.
Assign quintile scores (1–5) for each metric (5 = highest value). Concatenate scores (e.g., '5-4-5'). List top 10 customers with highest RFM score, including city/state.*/

WITH rfm_base AS (
    SELECT
        c.customer_unique_id,
        c.customer_city,
        c.customer_state,

        MAX(o.order_purchase_timestamp) AS last_order_date,

        DATEDIFF(
            '2018-10-17',
            MAX(o.order_purchase_timestamp)
        ) AS recency,

        COUNT(DISTINCT o.order_id) AS frequency,

        ROUND(SUM(oi.price),2) AS monetary

    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY
        c.customer_unique_id,
        c.customer_city,
        c.customer_state
),

rfm_score AS (

    SELECT
        *,

        /* Smaller recency is better */
        6 - NTILE(5) OVER (ORDER BY recency) AS recency_score,

        /* Larger frequency is better */
        NTILE(5) OVER (ORDER BY frequency) AS frequency_score,

        /* Larger monetary is better */
        NTILE(5) OVER (ORDER BY monetary) AS monetary_score

    FROM rfm_base
)

SELECT

    customer_unique_id,
    customer_city,
    customer_state,

    recency,
    frequency,
    monetary,

    recency_score,
    frequency_score,
    monetary_score,

    CONCAT(
        recency_score,'-',
        frequency_score,'-',
        monetary_score
    ) AS rfm_score

FROM rfm_score

ORDER BY

    recency_score DESC,
    frequency_score DESC,
    monetary_score DESC,
    monetary DESC

LIMIT 10;






-- Task 3 – Seller Performance & Underperformers

-- 3.1 Per seller: total revenue, avg delivery days (purchase → delivered), avg review score (for orders they participated in), total orders fulfilled.

select distinct c.customer_id,sum(o.price)as revenue, count(os.order_id)as order_count, avg(r.review_score)as avg_review, avg(datediff(order_delivered_customer_date,order_purchase_timestamp))as avg_date_diff
from customers c
join orders os
on c.customer_id=os.customer_id
join order_items o
on o.order_id=os.order_id
join order_reviews r
on r.order_id=o.order_id
group by c.customer_id;


-- 3.2 Rank sellers within each state by revenue using RANK().

select s.seller_id, RANK() OVER (ORDER BY sum(o.price) DESC)AS seller_rank
from sellers s
join order_items o
on s.seller_id=o.seller_id
group by s.seller_id;

-- 3.3 Identify underperformers: sellers with avg delivery time > (overall avg delivery time + 2 * overall stddev) AND avg review score < overall avg review score.

select s.seller_id,
avg(datediff(order_delivered_customer_date, order_purchase_timestamp))as avg_delivery_time,
avg(r.review_score)as avg_review
from sellers s
join order_items o
on s.seller_id=o.seller_id
join order_reviews r 
on r.order_id=o.order_id
join orders os 
on o.order_id=os.order_id
group by s.seller_id
having avg_delivery_time >
(select 
avg(datediff(order_delivered_customer_date,order_purchase_timestamp)) 
+ (2 * stddev(datediff(order_delivered_customer_date,order_purchase_timestamp)))
from orders)
AND avg_review <(SELECT avg(r.review_score) from order_reviews);



 -- Task 4 – Geographical & Shipping Analysis
 
-- 4.1 Per customer state: total revenue, unique customers, avg delivery time (days), % of late deliveries (actual > estimated).

select customer_state,
sum(o.price) as total_revenue,
count(distinct(c.customer_id))as cust_count ,
avg(datediff(order_delivered_customer_date, order_purchase_timestamp))as avg_delivery_time,
ROUND(SUM(CASE
                WHEN order_delivered_customer_date > order_estimated_delivery_date
                THEN 1
                ELSE 0
            END) * 100.0 / COUNT(*),2) AS late_delivery_percentage
from
customers c
join orders os
on c.customer_id=os.customer_id
join order_items o
on o.order_id=os.order_id
group by customer_state;



-- 4.2 Top 5 cities with highest average review score, considering only cities with at least 50 orders.

select c.customer_city,
avg(r.review_score)as avg_review,
count(os.order_id)as order_counts
from
customers c
join orders os
on c.customer_id=os.customer_id
join order_reviews r
on r.order_id=os.order_id
group by c.customer_city
having count(os.order_id)>50
order by order_counts desc
limit 3;


-- 4.3 State to state patterns: compare avg delivery time and avg freight value when seller state ≠ customer state vs. same state.

select c.customer_city,
CASE
WHEN  s.seller_city=c.customer_city THEN 'SAME STATE'
ELSE 'DIFF STATE'
END AS types,
avg(datediff(order_delivered_customer_date, order_purchase_timestamp))as avg_delivery_time,
avg(freight_value)
from orders os
join order_items o 
on os.order_id=o.order_id
join customers c 
on c.customer_id=os.customer_id
join sellers s
on s.seller_id=o.seller_id
group by c.customer_city,types;


--  Task 5 – Payment Behavior & Installments Impact

-- 5.1 Most common payment type overall.

select 
p.payment_type,
count(o.order_id)as order_count
from order_payments p 
join order_items o 
on p.order_id=o.order_id
group by p.payment_type
order by order_count desc;



-- 5.2 Create bins by order total value (0‑50, 50‑100, 100‑200, 200‑500, 500+). For each bin, compute avg installments and % of orders using credit card.

with total_order as(
select o.order_id,
sum(o.price + o.freight_value)as total_value
from order_items o
group by o.order_id)

SELECT
CASE 
WHEN ot.total_value <=50 THEN '0-50'
WHEN ot.total_value <=100 THEN '50-100'
WHEN ot.total_value <= 200 THEN '100-200'
WHEN ot.total_value <= 500 THEN '200-500'
ELSE '500+' END AS order_value_bin,

AVG(p.payment_installments)as avg_installments,
sum(CASE WHEN payment_type = 'credit_card' THEN 1 ELSE 0 END)*100/COUNT(*) AS credit_card_percentage
from total_order ot
join order_payments p
on ot.order_id=p.order_id
group by order_value_bin;





-- 5.3 For credit‑card orders, group installments as (1, 2‑3, 4‑6, 7+). Calculate average review score and % of orders with review ≤ 3 per group.

-- Task 6 – Monthly Cohort Retention

/*Define cohort by month of customer’s first delivered order (YYYY-MM). Track retention percentage for months 0 through 6 (month since first purchase).
Output matrix: cohorts as rows, month offsets (0,1,2,3,4,5,6) as columns, retention % rounded to 2 decimals. Exclude incomplete current month.
Use only customers with delivered orders and calculate activity in each subsequent calendar month.*/