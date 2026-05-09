--CREATE DATABASE RetailAnalytics;
--GO
--USE RetailAnalytics;
--GO

--Queries:
--1. Total Revenue (Last 12 Months)
SELECT SUM(total_amount)
FROM sales
WHERE order_date >= DATEADD(month, -12, GETDATE());

SELECT COUNT(*) FROM sales;
GO


--2. Top 5 Best-Selling Products

SELECT TOP 5 product_id, SUM(quantity) AS total_qty
FROM sales
GROUP BY product_id
ORDER BY total_qty DESC;
GO

--3. Customers by Region

SELECT region, COUNT(*) AS customer_count
FROM customers
GROUP BY region;
GO

-- 4. Store with Highest Profit

SELECT TOP 1 store_id, SUM(profit) AS total_profit
FROM sales
GROUP BY store_id
ORDER BY total_profit DESC;
GO

--5. Return Rate by Category

SELECT p.category,
       COUNT(r.return_id) * 1.0 / COUNT(s.order_id) AS return_rate
FROM sales s
JOIN products p ON s.product_id = p.product_id
LEFT JOIN returns r ON s.order_id = r.order_id
GROUP BY p.category;
GO

--6. Average Revenue by Age Group

SELECT 
    CASE 
        WHEN age < 25 THEN 'Under 25'
        WHEN age BETWEEN 25 AND 45 THEN '25-45'
        ELSE '45+' 
    END AS age_group,
    AVG(total_amount) AS avg_revenue
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
GROUP BY CASE 
        WHEN age < 25 THEN 'Under 25'
        WHEN age BETWEEN 25 AND 45 THEN '25-45'
        ELSE '45+' 
    END;
    GO

-- 7. Sales Channel Profitability

SELECT sales_channel, AVG(profit) AS avg_profit
FROM sales
GROUP BY sales_channel;
GO

-- 8. Monthly Profit Trend by Region (Last 2 Years)

SELECT 
    sales_channel, -- Using channel instead of region if region is missing
    FORMAT(order_date, 'yyyy-MM') AS month_year, 
    SUM(profit) AS monthly_profit
FROM sales
GROUP BY sales_channel, FORMAT(order_date, 'yyyy-MM')
ORDER BY month_year DESC;
    GO

--9. Top 3 Products with Highest Return Rate per Category

WITH ReturnCalc AS (
    SELECT p.category, p.product_id,
           COUNT(r.return_id) * 1.0 / COUNT(s.order_id) AS r_rate,
           DENSE_RANK() OVER(PARTITION BY p.category ORDER BY COUNT(r.return_id) * 1.0 / COUNT(s.order_id) DESC) as rank
    FROM sales s
    JOIN products p ON s.product_id = p.product_id
    LEFT JOIN returns r ON s.order_id = r.order_id
    GROUP BY p.category, p.product_id
)
SELECT * FROM ReturnCalc WHERE rank <= 3;
GO

--10. Top 5 Profitable Customers & Tenure

SELECT TOP 5 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name, 
    SUM(s.profit) AS total_profit, 
    c.customer_tenure
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
GROUP BY c.first_name, c.last_name, c.customer_tenure
ORDER BY total_profit DESC;
GO


--SELECT TOP 1 * FROM customers;
-- Check the first 5 values from both sides
SELECT TOP 5 store_id AS Sales_IDs FROM sales;
SELECT TOP 5 store_id AS Store_IDs FROM stores;