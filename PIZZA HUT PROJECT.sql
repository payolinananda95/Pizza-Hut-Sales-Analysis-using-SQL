CREATE DATABASE PIZZAHUT;
USE PIZZAHUT;
SELECT * FROM PIZZAS;
SELECT * FROM pizza_types;
SELECT * FROM orders;
SELECT * FROM order_details;

--BASICS
--Q1. Retrieve the total number of orders placed.

select count(order_id) as Total_Orders from orders;

--Q.2. Calculate the total revenue generated from pizza sales.

select
round(sum(od.quantity * p.price),2) as Total_Revenue
from order_details od
join PIZZAS p
on p.pizza_id = od.pizza_id;

--Q.3. Identify the highest-priced pizza.

select top 1
pt.name as [pizza name],
p.price as [pizza price]
from pizza_types pt
join PIZZAS p
on pt.pizza_type_id = p.pizza_type_id
order by price desc;


--Q.4. Identify the most common pizza size ordered.

SELECT 
    p.size,
    COUNT(od.quantity) AS order_count
FROM 
    pizzas p
JOIN 
    order_details od ON p.pizza_id = od.pizza_id
GROUP BY 
    p.size
ORDER BY 
    order_count DESC;

--Q.5. List the top 5 most ordered pizza types along with their quantities.

select top 5
pt.name,
sum(cast(od.quantity as int)) as Quantity
from pizza_types pt
join PIZZAS p
on pt.pizza_type_id = p.pizza_type_id
join order_details od
on od.pizza_id = p.pizza_id
group by name
order by quantity desc;

--INTERMEDIATE
--Q.6. Join the necessary tables to find the total quantity of each pizza category ordered.

select
pt.category,
sum(cast(od.quantity as int)) as Order_Quantity
from pizza_types pt
join PIZZAS p
on pt.pizza_type_id = p.pizza_type_id
join order_details od
on od.pizza_id = p.pizza_id
group by category
order by Order_Quantity desc;

--Q.7. Determine the distribution of orders by hour of the day.

SELECT 
    DATEPART(HOUR,time) AS Order_Hour,
    COUNT(order_id) AS Order_Count
FROM 
    orders
GROUP BY 
    DATEPART(HOUR, time)
ORDER BY
    Order_Count desc;


--Q.8. Join relevant tables to find the category-wise distribution of pizzas.

select
category,
count(name)
from pizza_types
group by category
order by 1;


--Q.9. Group the orders by date and calculate the average number of pizzas ordered per day.

SELECT 
AVG(Orders) AS Avg_Pizzas_Per_Day
FROM 
(
SELECT 
o.date,
SUM(CAST(od.quantity AS INT)) AS Orders
FROM orders o
JOIN 
order_details od ON o.order_id = od.order_id
GROUP BY 
o.date) AS Order_Quantity;


--Q.10. Determine the top 3 most ordered pizza types based on revenue.

select top 3
pt.name,
sum(cast(od.quantity as int) * p.price) as Revenue
from pizza_types pt
join PIZZAS p
on pt.pizza_type_id = p.pizza_type_id
join order_details od
on od.pizza_id = p.pizza_id
group by name
order by Revenue desc;


--ADVANCE
--Q.11. Calculate the percentage contribution of each pizza type to total revenue.

select
pt.category,
round(sum(cast(od.quantity as int) * p.price) / (select
round(sum(od.quantity * p.price),2) as Total_Sales
from order_details od
join PIZZAS p
on p.pizza_id = od.pizza_id)*100,2) as Revenue
from pizza_types pt
join PIZZAS p
on pt.pizza_type_id = p.pizza_type_id
join order_details od
on od.pizza_id = p.pizza_id
group by category
order by Revenue desc;


--Q.12. Analyze the cumulative revenue generated over time.

select
date,
sum(Revenue) over (order by date) as Cumulative_Revenue
from 
(select
o.date,
sum(cast(od.quantity as int) * p.price) as Revenue
from order_details od
join PIZZAS p
on od.pizza_id = p.pizza_id
join orders o
on o.order_id =od.order_id
group by date) as Sales;


--Q.13. Determine the top 3 most ordered pizza types based on revenue for each pizza category.

SELECT
    category,
    name,
    Revenue
FROM (
    SELECT
        category,
        name,
        Revenue,
        RANK() OVER (PARTITION BY category ORDER BY Revenue DESC) AS rn
    FROM (
        SELECT
            pt.category,
            pt.name,
            SUM(CAST(od.quantity AS INT) * p.price) AS Revenue
        FROM 
            pizza_types pt
        JOIN 
            pizzas p ON pt.pizza_type_id = p.pizza_type_id
        JOIN 
            order_details od ON od.pizza_id = p.pizza_id
        GROUP BY 
            pt.category, pt.name
    ) AS a
) AS b
WHERE 
    rn <= 3;





































