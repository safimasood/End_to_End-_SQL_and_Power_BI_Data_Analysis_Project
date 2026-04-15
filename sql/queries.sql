
use pizza_sales;
-- Q1. What is the total number of orders placed?
select count(order_id) as Total_Orders from orders;

-- Q2. What is the total revenue generated from all pizza sales? 

select d.quantity , p.price 
from order_details d 
inner join pizzas p 
on d.pizza_id = p.pizza_id
limit 10;

select sum(d.quantity * p.price) 
from order_details d 
inner join pizzas p 
on d.pizza_id = p.pizza_id;

-- Q3. What is the highest priced pizza? (name and price)
select max(price) as Max_Price_Pizza from pizzas;

select pizza_id as Max_Priced_Pizza, price as Price 
from pizzas
where price = (select max(price) from pizzas);

select pizza_id as Max_Priced_Pizza, price as Price
from pizzas
order by price desc
limit 1;

select p.pizza_id, pt.name, p.price
from pizzas p
inner join pizza_types pt 
on p.pizza_type_id = pt.pizza_type_id
where p.price = (select max(price) from pizzas);

-- Q4. What is the most common pizza size ordered?

select pizza_id as `Most Ordered Pizza`, count(*) as total from order_details
group by pizza_id
order by total desc
limit 1;

SELECT p.pizza_id, p.size, COUNT(*) AS total, pt.name
FROM order_details od
JOIN pizzas p ON p.pizza_id = od.pizza_id
JOIN pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY p.pizza_id, pt.name, p.size   -- ⚠️ fix: add pt.name & p.size in GROUP BY
ORDER BY total DESC
LIMIT 1;


SELECT p.size as `Most Order Size`, COUNT(p.size) AS total
FROM order_details od
JOIN pizzas p ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY total DESC
LIMIT 1;

SELECT p.size, COUNT(p.size) AS total_orders
FROM order_details od
JOIN pizzas p ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY total_orders DESC;


-- create VIEW ----
create view Group_by_Size as
select 
	od.pizza_id, 
    pt.name, 
    p.size 
from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id;

select * from Group_by_Size limit 10;

select pizza_id, name, size, count(size) from Group_by_Size group by pizza_id, size;
select size, count(size) as Count_by_size from Group_by_Size group by size;


-- Q5. List the top 5 most ordered pizza types with their quantities.

select od.pizza_id, pt.name as Pizza, sum(od.quantity) as `Total Quantity` from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pizza_id 
order by sum(od.quantity) desc
limit 5;

-- 🟡 INTERMEDIATE LEVEL
-- Q6. Find the total quantity ordered for each pizza category (Classic, Veggie, Supreme, Chicken).

select pt.category, count(od.quantity) as `Quantity Ordered`
from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.category;

-- Q7. Find the distribution of orders by hour of the day.

select count(*) from orders; -- 21350
select count(*) from order_details; -- 48620

select 
	hour(order_time) as `Hour`, 
    count(order_id) as `Total Order` 
from orders
group by hour(order_time)
order by count(order_id) desc;

-- Q8. Find the category-wise distribution of pizzas (how many pizza types per category).
select category, count(name) as `Total Pizza` 
from pizza_types 
group by category
order by `Total Pizza`; 

-- Q9. Calculate the average number of pizzas ordered per day.

select 
	dayname(order_date) as `Weekday`,  
	count(order_id) as `Total Orders`
from orders
group by `Weekday`
order by `Total Orders` desc;

-- Q10. Find the top 3 most ordered pizza types based on total revenue.

select pt.name, sum(d.quantity * p.price) as `Total Revenue` 
from order_details d 
join pizzas p on d.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.name
order by `Total Revenue` desc
limit 3;

-- Q11. Calculate the percentage revenue contribution of each pizza category to total revenue

select 
	pt.category, 
    sum(p.price * od.quantity) as `Total Revenue`,
    round(
		sum(p.price * od.quantity) / (select sum(p.price * od.quantity) 
									from pizzas p 
									join order_details od on od.pizza_id = p.pizza_id) * 100, 2) as Precentage
from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by category
order by `Total Revenue` desc; 

-- Q12. Analyze the cumulative revenue generated over time (running total by date).

SELECT 
    order_date,
    daily_revenue,
    SUM(daily_revenue) OVER (ORDER BY order_date) AS cumulative_revenue
FROM (
    SELECT 
        o.order_date,
        ROUND(SUM(p.price * od.quantity), 2) AS daily_revenue
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    GROUP BY o.order_date
) AS daily_sales
ORDER BY order_date;

SELECT 
    name,
    price,
    RANK() OVER (ORDER BY price DESC) AS price_rank
FROM pizzas p
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id;


SELECT 
    pt.category,
    pt.name,
    ROUND(SUM(od.quantity * p.price), 2) AS revenue,
    RANK() OVER (
        PARTITION BY pt.category      -- rank within each category
        ORDER BY SUM(od.quantity * p.price) DESC
    ) AS rank_in_categoryg
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category, pt.name;

SELECT 
    ROW_NUMBER() OVER (ORDER BY price DESC) AS row_num,
    name,
    price
FROM pizzas p
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id;


-- Q13. Find the top 3 most ordered pizza types by revenue for each category.

SELECT category, name, revenue, rnk
FROM (
    SELECT 
        pt.category,
        pt.name,
        ROUND(SUM(od.quantity * p.price), 2) AS revenue,
        RANK() OVER (
            PARTITION BY pt.category        -- restart rank for each category
            ORDER BY SUM(od.quantity * p.price) DESC
        ) AS rnk
    FROM order_details od
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category, pt.name
) AS ranked_pizzas
WHERE rnk <= 3
ORDER BY category, rnk;



-- Q14 — Month With Highest Orders in 2015
SELECT 
    MONTHNAME(order_date) AS month_name,
    MONTH(order_date) AS month_number,
    COUNT(order_id) AS total_orders
FROM orders
WHERE YEAR(order_date) = 2015       -- filter year 2015
GROUP BY month_name, month_number
ORDER BY total_orders DESC
LIMIT 1;                            -- only highest month

SELECT 
    MONTHNAME(order_date) AS month_name,
    MONTH(order_date) AS month_number,
    COUNT(order_id) AS total_orders
FROM orders
WHERE YEAR(order_date) = 2015
GROUP BY month_name, month_number
ORDER BY month_number ASC; 

SELECT 
    MONTHNAME(order_date) AS month_name,
    MONTH(order_date) AS month_number,
    COUNT(order_id) AS total_orders
FROM orders
WHERE YEAR(order_date) = 2015
GROUP BY month_name, month_number
ORDER BY month_number ASC; 

-- Q15 — Pizzas That Were Never Ordered

SELECT 
    p.pizza_id,
    pt.name,
    p.size
FROM pizzas p
LEFT JOIN order_details od ON p.pizza_id = od.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
WHERE od.pizza_id IS NULL;

SELECT 
    p.pizza_id,
    pt.name,
    p.size
FROM pizzas p
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
WHERE p.pizza_id NOT IN (
    SELECT DISTINCT pizza_id        
    FROM order_details
);

USE pizza_sales;
--  VIEWs -- 
CREATE VIEW daily_revenue AS
SELECT DATE(o.order_date),
       SUM(od.quantity * p.price) as revenue
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY DATE(o.order_date);

-- -- View 2: Revenue by Category
create view revenue_by_category as
select pt.category, sum(od.quantity * p.price) as revenue
from order_details as od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.category;

select * from revenue_by_category;


-- View 3: Revenue by Pizza Size


create view revenue_by_size as
SELECT p.size, sum(od.quantity * p.price) AS total_revenue
FROM order_details od
JOIN pizzas p ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY total_revenue DESC;

-- View 4: Hourly Order Distribution

create view order_dist_by_hour as
select 
		hour(order_time) as Hours, 	
        count(order_id) as Orders
from orders 
group by Hours
order by Orders desc;


-- View 5: Top 10 Pizzas by Revenue

create view top_10_pizza as
select pt.name as Pizza, sum(p.price * od.quantity) as revenue
from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.name
order by revenue desc
limit 10;






























