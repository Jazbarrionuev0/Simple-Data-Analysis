--Aggregation, grouping, window functions, CTEs, filtering, functions, schema objects, sorting, temp table 

--Top 5 customers by quantity sold:
WITH customer_sales AS (
  SELECT CustomerID, SUM(Quantity) AS total_quantity
  FROM ecommerce_data
  GROUP BY CustomerID
)
SELECT *
FROM customer_sales
ORDER BY total_quantity DESC
LIMIT 5;

--Temporary table
CREATE TEMP TABLE high_value_orders AS
SELECT *
FROM ecommerce_data
WHERE Quantity * UnitPrice > 500;

SELECT 
  Country,
  ROUND(AVG(Quantity * UnitPrice), 2) AS avg_high_value
FROM high_value_orders
GROUP BY Country
ORDER BY avg_high_value DESC;


--Rank of customers by spending in each country:
SELECT 
  CustomerID, 
  Country,
  SUM(Quantity * UnitPrice) AS TotalSpent,
  RANK() OVER (PARTITION BY Country ORDER BY SUM(Quantity * UnitPrice) DESC) AS rank_in_country
FROM ecommerce_data
GROUP BY CustomerID, Country;

--Total revenue per country:
SELECT Country, ROUND(SUM(Quantity * UnitPrice), 2) AS TotalRevenue
FROM ecommerce_data
GROUP BY Country
ORDER BY TotalRevenue DESC;

--Top customers view
CREATE VIEW top_customers AS
SELECT CustomerID, SUM(Quantity * UnitPrice) AS TotalSpent
FROM ecommerce_data
GROUP BY CustomerID
HAVING SUM(Quantity * UnitPrice) > 1000;

SELECT * FROM top_customers;

--Convert InvoiceDate to date and extract year/month:
SELECT 
  InvoiceNo,
  CAST(InvoiceDate AS DATE) AS InvoiceDate,
  EXTRACT(YEAR FROM InvoiceDate) AS Year,
  EXTRACT(MONTH FROM InvoiceDate) AS Month
FROM ecommerce_data;

--See which months belong to which year
SELECT DISTINCT 
  EXTRACT(YEAR FROM InvoiceDate) AS year,
  EXTRACT(MONTH FROM InvoiceDate) AS month,
FROM ecommerce_data
ORDER BY year, month;

--Because most date is from 2011, I compute a rank for months sales of 2011
WITH monthly_sales_2011 AS (
  SELECT 
    EXTRACT(MONTH FROM InvoiceDate) AS month,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total_sales
  FROM ecommerce_data
  WHERE EXTRACT(YEAR FROM InvoiceDate) = 2011
  GROUP BY EXTRACT(MONTH FROM InvoiceDate)
)
SELECT 
  month,
  total_sales,
  RANK() OVER (ORDER BY total_sales DESC) AS sales_rank
FROM monthly_sales_2011
ORDER BY sales_rank;

