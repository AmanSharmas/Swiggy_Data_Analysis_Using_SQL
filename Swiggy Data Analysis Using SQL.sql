/*
1. List all users who have never placed an order.
2. Average Price/dish.
3. Find the top restaurant in terms of the number of orders for a given month.
4. restaurants with monthly sales greater than x for.
5. Show all orders with order details for a particular customer in a particular date range
6. Find restaurants with max repeated customers 
7. Month over month revenue growth of swiggy
8. Customer - favorite food
9. What is the average order value per user.
10. What is the average rating for each restaurant.
*/

-- 1. List all users who have never placed an order.

SELECT *
FROM users;

SELECT *
FROM orders;

SELECT name
FROM users
WHERE user_id NOT IN (
    SELECT user_id
    FROM orders
);

SELECT 
    u.name,
    o.order_id
FROM users AS u
LEFT JOIN orders AS o 
    ON u.user_id = o.user_id
WHERE o.user_id IS NULL;


-- 2. Average Price/dish.
-- 2.1 Average price by each food type.

SELECT *
FROM food;

SELECT *
FROM menu;

SELECT 
    f.f_name,
    AVG(m.price)
FROM food AS f
LEFT JOIN menu AS m 
    ON m.f_id = f.f_id
GROUP BY f.f_name;

SELECT DISTINCT
    f.type,
    AVG(m.price) OVER (PARTITION BY f.type) AS avg_price
FROM food AS f
LEFT JOIN menu AS m 
    ON m.f_id = f.f_id;


-- 3. Find the top restaurant in terms of the number of orders for a given month.

SELECT *
FROM orders;

WITH total_orders AS (
    SELECT 
        r.r_name,
        MONTHNAME(STR_TO_DATE(o.date, '%d-%m-%Y')) AS months,
        COUNT(o.order_id) AS order_c
    FROM orders o
    LEFT JOIN restaurants r 
        ON r.r_id = o.r_id
    GROUP BY r.r_name, months
)
SELECT 
    r_name,
    months,
    order_c
FROM (
    SELECT 
        r_name,
        months,
        order_c,
        DENSE_RANK() OVER (
            PARTITION BY months 
            ORDER BY order_c DESC
        ) AS rnk
    FROM total_orders
) AS ranked_orders
WHERE rnk = 1;


-- 4. restaurants with monthly sales greater than x for.

SELECT 
    r.r_name,
    SUM(o.amount) AS total_sales,
    MONTHNAME(STR_TO_DATE(o.date, '%d-%m-%Y')) AS months
FROM orders o
LEFT JOIN restaurants r 
    ON r.r_id = o.r_id
GROUP BY r.r_name, months
HAVING months LIKE 'June'
   AND total_sales > 500;


-- 5. Show all orders with order details for a particular customer 
--    in a particular date range

SELECT *
FROM users
WHERE name = 'Neha';

SELECT *
FROM orders;

SELECT *
FROM order_details;

SELECT 
    u.name,
    o.order_id,
    r.r_name,
    f.f_name,
    o.date
FROM users u
JOIN orders o 
    ON u.user_id = o.user_id
JOIN order_details od 
    ON o.order_id = od.order_id
JOIN restaurants r 
    ON r.r_id = o.r_id
JOIN food f 
    ON f.f_id = od.f_id
WHERE u.name = 'Neha'
  AND STR_TO_DATE(o.date, '%d-%m-%Y') 
      BETWEEN '2022-07-01' AND '2022-07-15'
ORDER BY date;


-- 6. Find restaurants with max repeated customers 

WITH final AS (
    SELECT 
        res.r_name,
        o.user_id,
        COUNT(o.user_id) AS repeated_users
    FROM restaurants res
    JOIN orders o 
        ON o.r_id = res.r_id
    GROUP BY 
        res.r_name,
        o.user_id
    HAVING COUNT(o.user_id) > 1
)
SELECT 
    r_name,
    COUNT(repeated_users) AS total_repeated_users
FROM final
GROUP BY r_name
ORDER BY total_repeated_users DESC
LIMIT 1;


-- 7. Month over month revenue growth of swiggy

WITH sales AS (
    SELECT 
        MONTH(STR_TO_DATE(o.date, '%d-%m-%Y')) AS month_no,
        MONTHNAME(STR_TO_DATE(o.date, '%d-%m-%Y')) AS month_name,
        SUM(o.amount) AS total_revenue
    FROM orders o
    GROUP BY month_no, month_name
)
SELECT 
    month_name,
    (total_revenue - LAG(total_revenue) OVER (ORDER BY month_no))
    / LAG(total_revenue) OVER (ORDER BY month_no) * 100 
        AS growth_percent
FROM sales
ORDER BY month_no;


-- 8. Customer - favorite food

SELECT *
FROM food;

SELECT *
FROM orders;

SELECT *
FROM order_details;

WITH temp AS (
    SELECT 
        o.user_id,
        od.f_id,
        COUNT(od.f_id) AS items_ordered
    FROM orders o
    JOIN order_details od 
        ON o.order_id = od.order_id
    GROUP BY o.user_id, od.f_id
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (
               PARTITION BY user_id 
               ORDER BY items_ordered DESC
           ) AS rnk
    FROM temp
)
SELECT 
    u.name,
    f_name,
    items_ordered AS frequency
FROM ranked r
JOIN users u 
    ON u.user_id = r.user_id
JOIN food f 
    ON r.f_id = f.f_id
WHERE rnk = 1;


-- 9. What is the average order value per user.

SELECT 
    AVG(amount) AS avg_order_value
FROM orders
GROUP BY user_id;


-- 10. What is the average rating for each restaurant.

SELECT 
    r.r_name,
    ROUND(AVG(o.restaurant_rating), 2) AS avg_restaurant_rating
FROM orders o
JOIN restaurants r 
    ON o.r_id = r.r_id
GROUP BY r.r_name;
