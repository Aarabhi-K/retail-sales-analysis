
# Retail Sales Analysis | SQL & Tableau

## Project Overview

This project analyzes online retail transactions to evaluate sales performance, revenue trends, product demand, customer behavior, and geographic sales distribution.

The objective is to transform raw transactional data into actionable business insights using SQL and Tableau.

## Interactive Tableau Dashboard

[View Retail Sales Dashboard](https://public.tableau.com:9443/views/RetailSalesAnalysis_17961937368940/Dashboard1?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

## Tools & Technologies

- MySQL Workbench
- SQL
- Tableau Public
- Microsoft Excel

## Dataset

- Source: [UCI Online Retail Dataset](https://archive.ics.uci.edu/dataset/352/online-retail)
- Imported records: 38,208
- Analysis period: December 1–20, 2010
- Currency: British Pounds (GBP)

## Project Workflow

### 1. Data Exploration and Cleaning

- Imported transactional data into MySQL.
- Validated record counts and data types.
- Identified missing customer IDs and potential duplicate records.
- Excluded cancelled transactions and non-positive quantities and prices.
- Converted invoice dates into DATETIME format.
- Created a separate cleaned dataset.

### 2. SQL Data Analysis

- Calculated key sales performance indicators.
- Analyzed daily revenue trends.
- Identified top-performing products by revenue and quantity.
- Evaluated country-level sales performance.
- Analyzed customer purchasing behavior.
- Calculated revenue growth using window functions.

### 3. Key Performance Indicators

| Metric | Result |
|---|---:|
| Total Sales Revenue | £735,081.93 |
| Total Orders | 1,405 |
| Total Quantity | 321,224 |
| Unique Identified Customers | 847 |
| Average Order Value | £523.19 |

### 4. Key Business Insights

- December 7 recorded the highest daily revenue of £99,618.20.
- Regency Cakestand 3 Tier was the highest revenue-generating product, contributing £24,565.75.
- World War 2 Gliders was the highest-selling product by quantity, with 5,095 units.
- The United Kingdom was the largest revenue-generating market.
- High sales volume does not necessarily translate into high revenue. Product pricing also plays an important role.

### 5. Tableau Dashboard

Developed a Tableau dashboard featuring:

- Sales KPI cards
- Daily revenue trends
- Top 10 products by revenue
- Top 10 products by quantity sold
- Top 10 countries by revenue

## SQL Skills Demonstrated

- SELECT, WHERE and ORDER BY
- GROUP BY and HAVING
- Aggregate functions
- CASE expressions
- Subqueries
- Date conversion
- Window functions
- Data quality validation

## Business Recommendations

- Prioritize inventory availability for high-demand products.
- Evaluate pricing strategies for high-volume products.
- Investigate the drivers behind daily revenue fluctuations.
- Assess opportunities to expand international sales.

## Data Limitations

- The analysis uses a partial extract of the original 541,909-record dataset.
- December 20 contains incomplete daily data.
- Revenue excludes returns and cancellations and does not represent net revenue.
- Missing customer IDs are excluded from customer-specific metrics.
- Potential duplicate transactions require further validation.
- Product classifications and non-merchandise entries require additional review.
- Profitability was not assessed because cost data was unavailable.
