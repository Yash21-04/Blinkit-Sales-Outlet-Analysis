# Blinkit Sales & Outlet Performance Analysis

A data analysis project based on Blinkit grocery sales data using **MySQL and Power BI**.

The main goal of this project was to understand how sales vary across products, outlet types, outlet locations, outlet sizes, and other product attributes, and then present the findings through an interactive Power BI dashboard.

## Project Overview

I started the analysis by working with the raw Blinkit dataset in MySQL. I checked the data, cleaned the required fields, and then wrote SQL queries to analyze sales and outlet performance.

After completing the SQL analysis, I used Power BI to build an interactive dashboard where the results can be explored using filters and different metrics.

The project mainly focuses on answering questions such as:

- Which product categories generate the most sales?
- Which categories have the lowest sales?
- Which outlet types contribute the most sales?
- Which outlet type has better sales per outlet?
- Which outlet location tier performs best?
- How does outlet size relate to sales?
- How are Low Fat and Regular products performing?
- How do sales vary by outlet establishment year?

## Tools Used

- MySQL
- Power BI
- DAX

## Dataset

## Dataset

The project uses the BlinkIT Grocery Data dataset containing 8,523 records.

The dataset includes product and outlet attributes such as Item Type, Item Fat Content, Outlet Type, Outlet Size, Outlet Location Type, Sales and Rating.

Dataset source:
[BlinkIT Grocery Sales Dataset - Kaggle](https://www.kaggle.com/datasets/lavudyaswamy/blinkit-grocery-sales-dataset-excel)

The listed dataset license is CC0: Public Domain.

## SQL Analysis

I used MySQL for data cleaning, exploration and business analysis.

Some of the SQL concepts used in the project include:

- SELECT and filtering
- GROUP BY and aggregations
- CASE statements
- CTEs
- Window functions
- Ranking
- Percentage calculations
- Sorting and limiting results
- Sales and average calculations

The analysis covered product categories, fat content, outlet types, outlet location tiers, outlet size and establishment year.

## Power BI Dashboard

The final dashboard is called **Blinkit Sales & Outlet Performance**.

It contains:

### KPI Cards

- Total Sales
- Average Sales
- Average Rating
- Number of Outlets

### Product Analysis

- Top 10 Product Categories by Sales
- Sales Mix by Fat Content
- Fat Content Sales by Outlet Tier

### Outlet Analysis

- Sales by Outlet Type
- Sales per Outlet
- Sales Contribution %
- Sales by Outlet Location Tier
- Sales by Outlet Size

### Other Analysis

- Sales by Outlet Establishment Year
- Interactive metric selection
- Outlet Location Type filter
- Outlet Size filter
- Item Type filter

## Key Findings

### Product Categories

Fruits and Vegetables had the highest sales at around **$178K**, followed closely by Snack Foods at around **$175K**.

The lowest-selling category was Seafood, with sales of approximately **$9.1K**.

This shows a large difference in sales performance between product categories.

### Outlet Type

Supermarket Type1 generated the highest total sales at approximately **$787.5K** and contributed around **65.5%** of total sales.

However, looking at sales per outlet gives a slightly different picture. Supermarket Type2 recorded the highest sales per outlet at approximately **$131.5K**.

This was useful for comparing overall sales with outlet-level productivity.

### Outlet Location

Tier 3 had the highest sales contribution at **39.29%**, followed by Tier 2 at **32.72%** and Tier 1 at **27.99%**.

### Overall Performance

The dataset contains:

- **8,523 records**
- **10 outlets**
- **$1.20M total sales**
- **$141 average sales**
- **3.92 average rating**

## Business Recommendations

Based on the analysis:

1. High-selling categories such as Fruits and Vegetables and Snack Foods can be given more attention when planning product availability and assortment.

2. Low-selling categories should be investigated further before making decisions to reduce or increase their availability. For example, Seafood has relatively few records in the dataset, so its low sales should be considered along with its representation.

3. Outlet performance should be evaluated using both total sales and sales per outlet. Supermarket Type1 has the largest overall contribution, while Supermarket Type2 shows strong sales per outlet despite having only one outlet in the dataset.

## Dashboard

![Blinkit Sales & Outlet Overview](Dashboard/Blinkit_Sales_Outlet_Overview.png)

## Project Structure

```text
Blinkit-Sales-Outlet-Analysis/
│
├── README.md
│
├── SQL/
│   └── Blinkit_Sales_Analysis.sql
│
├── PowerBI/
│   └── Blinkit_Sales_Outlet_Analysis.pbix
│
├── Data/
│   └── BlinkIT_Grocery_Data.xlsx
│
└── Dashboard/
    └── Blinkit_Sales_Outlet_Overview.png