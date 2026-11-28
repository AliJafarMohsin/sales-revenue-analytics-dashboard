CREATE TABLE retail_sales (
    order_id VARCHAR(20) PRIMARY KEY,
    order_date DATE NOT NULL,
    region VARCHAR(20) NOT NULL,
    category VARCHAR(50) NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    quantity INT NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL,
    discount_pct NUMERIC(5, 2) NOT NULL,
    revenue NUMERIC(12, 2) NOT NULL,
    cost NUMERIC(12, 2) NOT NULL,
    profit NUMERIC(12, 2) NOT NULL
);

COPY retail_sales
FROM 'C:/Data Analyst Project/retail_sales_cleaned.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

SELECT COUNT(*) AS total_rows FROM retail_sales;
SELECT * FROM retail_sales LIMIT 5;


--1. Data Integrity & Sanity Check (First)
--- Run this to verify that no null, negative, or duplicate records remain:
SELECT
	COUNT(*) AS total_rows,
	COUNT(DISTINCT order_id) AS unique_orders,
	COUNT(*) FILTER (WHERE revenue IS NULL OR profit IS NULL OR quantity <= 0) AS bad_rows,
	MIN(order_date) AS earliest_order,
	MAX(order_date) AS latest_order
FROM retail_sales;


--2. Core Analytical Queries
-- Category Performance: Which product category is generating the highest revenue and profit.

SELECT 
    category,
    SUM(quantity) AS units_sold,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) * 100.0) / NULLIF(SUM(revenue), 0), 2) AS margin_pct
FROM retail_sales
GROUP BY category
ORDER BY total_revenue DESC;


-- Monthly Revenue & Growth Trend: How much sales occurred each month and how much it increased or decreased 
-- compared to the previous month (using the LAG window function).
WITH monthly_sales AS (
    SELECT 
        DATE_TRUNC('month', order_date)::DATE AS month_start,
        ROUND(SUM(revenue), 2) AS revenue,
        ROUND(SUM(profit), 2) AS profit
    FROM retail_sales
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT 
    month_start,
    revenue,
    profit,
    ROUND(
        ((revenue - LAG(revenue) OVER (ORDER BY month_start)) 
        / NULLIF(LAG(revenue) OVER (ORDER BY month_start), 0)) * 100, 2
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY month_start;



-- Top Products Within Each Category: Top 3 products in each category (using the DENSE_RANK window function).
WITH ranked_products AS (
    SELECT 
        category,
        product_name,
        ROUND(SUM(revenue), 2) AS total_revenue,
        DENSE_RANK() OVER (PARTITION BY category ORDER BY SUM(revenue) DESC) AS rnk
    FROM retail_sales
    GROUP BY category, product_name
)
SELECT category, product_name, total_revenue
FROM ranked_products
WHERE rnk <= 3
ORDER BY category, rnk;



-- Regional Profit Margin vs. Target (JOIN): Create a `region_targets` table and use an `INNER JOIN` to
-- compare which region is achieving its target margin.

CREATE TABLE IF NOT EXISTS region_targets (
    region VARCHAR(20) PRIMARY KEY,
    target_margin_pct NUMERIC(5, 2) NOT NULL
);

INSERT INTO region_targets (region, target_margin_pct) VALUES
    ('North', 28.00),
    ('South', 27.50),
    ('East', 27.00),
    ('West', 28.50)
ON CONFLICT (region) DO NOTHING;

SELECT 
    r.region,
    ROUND(SUM(r.revenue), 2) AS total_revenue,
    ROUND((SUM(r.profit) * 100.0) / NULLIF(SUM(r.revenue), 0), 2) AS actual_margin_pct,
    t.target_margin_pct,
    ROUND(((SUM(r.profit) * 100.0) / NULLIF(SUM(r.revenue), 0)) - t.target_margin_pct, 2) AS variance_pct
FROM retail_sales r
INNER JOIN region_targets t ON r.region = t.region
GROUP BY r.region, t.target_margin_pct
ORDER BY actual_margin_pct DESC;