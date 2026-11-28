# Sales & Revenue Performance Dashboard (Power BI, PostgreSQL & Excel)

## Overview
An end-to-end **Sales & Revenue Analytics** project built using **Excel (Power Query)**, **PostgreSQL**, and **Power BI** to clean and validate retail sales data, execute analytical SQL queries, and track revenue, profit margins, category sales, and regional performance through an interactive dashboard.

## Tech Stack
- **Data Cleaning & Preparation:** Microsoft Excel (Power Query)
- **Database & SQL Analysis:** PostgreSQL (`pgAdmin`) — Joins, CTEs, Window Functions (`LAG`, `DENSE_RANK`), Aggregations
- **Business Intelligence:** Power BI (KPI Cards, Dynamic Slicers, Trend & Category Visuals)

## Repository Structure
```text
sales-revenue-analytics-dashboard/
├── sql/
│   └── sales_revenue_analysis.sql      # Schema, sanity checks & analytical queries
├── powerbi/
│   ├── dashboard_overview.png          # Power BI dashboard screenshot
│   └── Retail_Sales_Analytics_PowerBi.pbix
├── Key_Analytical_Highlights.docx      # Summary of Excel, SQL & Power BI workflow
└── README.md