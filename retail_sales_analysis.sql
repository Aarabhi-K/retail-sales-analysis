
-- ==================================================
-- PROJECT: RETAIL SALES ANALYSIS
-- Tools: MySQL, Tableau, Excel
-- Dataset: UCI Online Retail
-- Period: December 1-20, 2010
-- Currency: GBP
-- ==================================================


-- 1. DATABASE CREATION
-- ==================================================

CREATE DATABASE IF NOT EXISTS retail_analysis;

USE retail_analysis;

-- Import the CSV into online_retail using
-- MySQL Workbench Table Data Import Wizard.


-- 2. DATA EXPLORATION
-- ==================================================

SELECT *
FROM online_retail
LIMIT 10;

DESCRIBE online_retail;

SELECT COUNT(*) AS total_rows
FROM online_retail;

SELECT COUNT(DISTINCT InvoiceNo) AS total_invoices
FROM online_retail;

SELECT COUNT(DISTINCT StockCode) AS total_products
FROM online_retail;

SELECT COUNT(DISTINCT CustomerID) AS total_customers
FROM online_retail
WHERE CustomerID IS NOT NULL
AND TRIM(CustomerID) <> '';

SELECT COUNT(DISTINCT Country) AS total_countries
FROM online_retail;


-- 3. DATA QUALITY CHECKS
-- ==================================================

-- Missing customer IDs

SELECT COUNT(*) AS missing_customers
FROM online_retail
WHERE CustomerID IS NULL
OR TRIM(CustomerID) = '';

-- Negative quantities

SELECT *
FROM online_retail
WHERE Quantity < 0;

-- Invalid or zero prices

SELECT *
FROM online_retail
WHERE UnitPrice <= 0;

-- Cancelled invoices

SELECT *
FROM online_retail
WHERE InvoiceNo LIKE 'C%';

-- Potential duplicate records

SELECT InvoiceNo,
       StockCode,
       Description,
       Quantity,
       InvoiceDate,
       UnitPrice,
       CustomerID,
       Country,
       COUNT(*) AS duplicate_count
FROM online_retail
GROUP BY InvoiceNo,
         StockCode,
         Description,
         Quantity,
         InvoiceDate,
         UnitPrice,
         CustomerID,
         Country
HAVING COUNT(*) > 1;


-- 4. DATA CLEANING
-- ==================================================

-- Create a separate clean table.
-- Preserve the original raw dataset.

CREATE TABLE online_retail_clean AS
SELECT *
FROM online_retail
WHERE Quantity > 0
AND UnitPrice > 0
AND InvoiceNo NOT LIKE 'C%';

-- Validate cleaned records

SELECT COUNT(*) AS clean_rows
FROM online_retail_clean;

-- Calculate excluded records

SELECT
    (SELECT COUNT(*) FROM online_retail) -
    (SELECT COUNT(*) FROM online_retail_clean)
    AS excluded_rows;

-- Check valid customer IDs

SELECT COUNT(*) AS identified_customer_rows
FROM online_retail_clean
WHERE CustomerID IS NOT NULL
AND TRIM(CustomerID) <> '';

-- Preview date conversion

SELECT InvoiceDate,
       STR_TO_DATE(
           InvoiceDate, '%m/%d/%y %H:%i'
       ) AS converted_date
FROM online_retail_clean
LIMIT 10;

-- Check invalid dates

SELECT COUNT(*) AS invalid_dates
FROM online_retail_clean
WHERE STR_TO_DATE(
    InvoiceDate, '%m/%d/%y %H:%i'
) IS NULL;

-- Create a DATETIME column

ALTER TABLE online_retail_clean
ADD COLUMN InvoiceDate_Converted DATETIME;

SET SQL_SAFE_UPDATES = 0;

UPDATE online_retail_clean
SET InvoiceDate_Converted =
    STR_TO_DATE(InvoiceDate, '%m/%d/%y %H:%i')
WHERE InvoiceDate_Converted IS NULL;

SET SQL_SAFE_UPDATES = 1;

-- Validate converted dates

SELECT InvoiceDate,
       InvoiceDate_Converted
FROM online_retail_clean
LIMIT 10;

SELECT COUNT(*) AS missing_dates
FROM online_retail_clean
WHERE InvoiceDate_Converted IS NULL;

-- Check analysis period

SELECT MIN(InvoiceDate_Converted) AS start_date,
       MAX(InvoiceDate_Converted) AS end_date
FROM online_retail_clean;

-- Count potential duplicate copies.
-- Retain records because duplication errors
-- cannot be confirmed from available fields.

SELECT SUM(duplicate_count - 1) AS extra_rows
FROM (
    SELECT COUNT(*) AS duplicate_count
    FROM online_retail_clean
    GROUP BY InvoiceNo,
             StockCode,
             Description,
             Quantity,
             InvoiceDate,
             UnitPrice,
             CustomerID,
             Country
    HAVING COUNT(*) > 1
) AS duplicates;


-- 5. KEY PERFORMANCE INDICATORS
-- ==================================================

-- Total positive sales revenue

SELECT ROUND(SUM(UnitPrice * Quantity), 2)
       AS total_revenue
FROM online_retail_clean;

-- Total orders

SELECT COUNT(DISTINCT InvoiceNo) AS total_orders
FROM online_retail_clean;

-- Total quantity

SELECT SUM(Quantity) AS total_units_sold
FROM online_retail_clean;

-- Unique identified customers

SELECT COUNT(DISTINCT CustomerID) AS unique_customers
FROM online_retail_clean
WHERE CustomerID IS NOT NULL
AND TRIM(CustomerID) <> '';

-- Average order value

SELECT ROUND(
    SUM(UnitPrice * Quantity) /
    COUNT(DISTINCT InvoiceNo), 2
) AS average_order_value
FROM online_retail_clean;


-- 6. DAILY REVENUE ANALYSIS
-- ==================================================

-- Daily revenue trend

SELECT DATE(InvoiceDate_Converted) AS sales_date,
       ROUND(SUM(UnitPrice * Quantity), 2)
       AS daily_revenue
FROM online_retail_clean
GROUP BY sales_date
ORDER BY sales_date;

-- Highest revenue day

SELECT DATE(InvoiceDate_Converted) AS sales_date,
       ROUND(SUM(UnitPrice * Quantity), 2)
       AS daily_revenue
FROM online_retail_clean
GROUP BY sales_date
ORDER BY daily_revenue DESC
LIMIT 1;

-- Lowest observed revenue day

SELECT DATE(InvoiceDate_Converted) AS sales_date,
       ROUND(SUM(UnitPrice * Quantity), 2)
       AS daily_revenue
FROM online_retail_clean
GROUP BY sales_date
ORDER BY daily_revenue ASC
LIMIT 1;

-- Lowest observed revenue day excluding
-- December 20, which contains partial-day data

SELECT DATE(InvoiceDate_Converted) AS sales_date,
       ROUND(SUM(UnitPrice * Quantity), 2)
       AS daily_revenue
FROM online_retail_clean
WHERE DATE(InvoiceDate_Converted) <> '2010-12-20'
GROUP BY sales_date
ORDER BY daily_revenue ASC
LIMIT 1;


-- 7. PRODUCT PERFORMANCE ANALYSIS
-- ==================================================

-- Identify alphabetic stock codes

SELECT DISTINCT StockCode, Description
FROM online_retail_clean
WHERE StockCode REGEXP '^[A-Za-z]+$';

-- Check inconsistent product descriptions

SELECT StockCode,
       COUNT(DISTINCT Description) AS description_count
FROM online_retail_clean
WHERE StockCode NOT IN ('POST', 'DOT', 'M', 'AMAZONFEE')
GROUP BY StockCode
HAVING COUNT(DISTINCT Description) > 1;

-- Review an example of inconsistent descriptions

SELECT DISTINCT StockCode, Description
FROM online_retail_clean
WHERE StockCode = '21109';

-- Top 10 products by revenue

SELECT StockCode,
       MAX(Description) AS product_name,
       ROUND(SUM(UnitPrice * Quantity), 2)
       AS total_revenue
FROM online_retail_clean
WHERE StockCode NOT IN ('POST', 'DOT', 'M', 'AMAZONFEE')
GROUP BY StockCode
ORDER BY total_revenue DESC
LIMIT 10;

-- Top 10 products by quantity sold

SELECT StockCode,
       MAX(Description) AS product_name,
       SUM(Quantity) AS total_quantity
FROM online_retail_clean
WHERE StockCode NOT IN ('POST', 'DOT', 'M', 'AMAZONFEE')
GROUP BY StockCode
ORDER BY total_quantity DESC
LIMIT 10;

-- Product revenue, quantity and average selling price

SELECT StockCode,
       MAX(Description) AS product_name,
       SUM(Quantity) AS total_quantity,
       ROUND(SUM(UnitPrice * Quantity), 2)
       AS total_revenue,
       ROUND(
           SUM(UnitPrice * Quantity) / SUM(Quantity), 2
       ) AS average_selling_price
FROM online_retail_clean
WHERE StockCode NOT IN ('POST', 'DOT', 'M', 'AMAZONFEE')
GROUP BY StockCode
ORDER BY total_revenue DESC
LIMIT 10;


-- 8. COUNTRY PERFORMANCE ANALYSIS
-- ==================================================

-- Top 10 countries by revenue

SELECT Country,
       ROUND(SUM(UnitPrice * Quantity), 2)
       AS total_revenue
FROM online_retail_clean
GROUP BY Country
ORDER BY total_revenue DESC
LIMIT 10;

-- Orders, revenue and customers by country

SELECT Country,
       COUNT(DISTINCT InvoiceNo) AS total_orders,
       ROUND(SUM(UnitPrice * Quantity), 2)
       AS total_revenue,
       COUNT(DISTINCT
           NULLIF(TRIM(CustomerID), '')
       ) AS unique_customers
FROM online_retail_clean
GROUP BY Country
ORDER BY total_revenue DESC;

-- Average order value by country

SELECT Country,
       ROUND(
           SUM(UnitPrice * Quantity) /
           COUNT(DISTINCT InvoiceNo), 2
       ) AS average_order_value
FROM online_retail_clean
GROUP BY Country
ORDER BY average_order_value DESC;


-- 9. CUSTOMER BEHAVIOR ANALYSIS
-- ==================================================

-- Top 10 customers by revenue

SELECT CustomerID,
       COUNT(DISTINCT InvoiceNo) AS total_orders,
       ROUND(SUM(UnitPrice * Quantity), 2)
       AS total_revenue
FROM online_retail_clean
WHERE CustomerID IS NOT NULL
AND TRIM(CustomerID) <> ''
GROUP BY CustomerID
ORDER BY total_revenue DESC
LIMIT 10;

-- Repeat customers

SELECT CustomerID,
       COUNT(DISTINCT InvoiceNo) AS total_orders
FROM online_retail_clean
WHERE CustomerID IS NOT NULL
AND TRIM(CustomerID) <> ''
GROUP BY CustomerID
HAVING COUNT(DISTINCT InvoiceNo) > 1
ORDER BY total_orders DESC;


-- 10. REVENUE GROWTH ANALYSIS
-- ==================================================

-- Revenue change from previous observed sales day

WITH daily_sales AS (
    SELECT DATE(InvoiceDate_Converted) AS sales_date,
           SUM(UnitPrice * Quantity) AS daily_revenue
    FROM online_retail_clean
    GROUP BY sales_date
),
revenue_comparison AS (
    SELECT sales_date,
           daily_revenue,
           LAG(daily_revenue) OVER (
               ORDER BY sales_date
           ) AS previous_revenue
    FROM daily_sales
)
SELECT sales_date,
       ROUND(daily_revenue, 2) AS daily_revenue,
       ROUND(previous_revenue, 2) AS previous_revenue,
       ROUND(
           (daily_revenue - previous_revenue) /
           NULLIF(previous_revenue, 0) * 100, 2
       ) AS revenue_growth_pct
FROM revenue_comparison
ORDER BY sales_date;


-- END OF PROJECT
-- ==================================================
