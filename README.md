# DataCo Smart Supply Chain Analytics

An end-to-end business analytics project using **PostgreSQL, SQL and Microsoft Power BI** to analyse supply chain operations, sales performance, product profitability, customer behaviour and customer retention.

## Project Overview

The project explores the DataCo Smart Supply Chain dataset to understand business performance across sales, logistics, products and customers.

Using SQL for data analysis and Power BI for interactive visualisation, the project examines operational inefficiencies, delivery performance, profitability patterns and customer purchasing behaviour.

The objective is to translate raw supply chain data into meaningful business insights that can support data-driven decision-making.

## Business Objectives

- Evaluate overall sales and profitability performance.
- Analyse delivery efficiency and identify patterns in late deliveries.
- Understand product and category-level profitability.
- Examine customer purchasing behaviour and repeat purchases.
- Analyse customer retention through monthly cohort analysis.
- Explore the relationship between discounts, profitability and customer behaviour.

## Dataset

**Dataset:** DataCo Smart Supply Chain Dataset  
**Source:** Kaggle

The dataset contains supply chain, order, product, customer, sales and delivery-related information.

The analysis uses order and order-item-level information. Care is taken to distinguish order-level metrics from item-level metrics to avoid duplicate counting.

## Technology Stack

| Technology | Purpose |
|---|---|
| PostgreSQL | Database management and SQL analysis |
| pgAdmin 4 | SQL development and execution |
| Microsoft Power BI | Interactive dashboards and visualisation |
| Power Query | Data transformation |
| Git and GitHub | Version control and project documentation |

## Data Analysis Workflow

1. **Data Preparation:** Prepared and structured the supply chain dataset for analysis.
2. **Database Management:** Used PostgreSQL to store and query the analytical dataset.
3. **SQL Analysis:** Developed SQL queries for operational, sales, product and customer analytics.
4. **Data Modelling:** Connected the cleaned dataset to Power BI.
5. **Visualisation:** Developed a multi-page interactive dashboard to explore business performance.
6. **Business Analysis:** Examined operational trends, profitability, customer behaviour and retention patterns.

## Power BI Dashboard

The Power BI report consists of five pages.

### 1. Cover Page

![Project Cover](Dashboard-Screenshots/01_Cover_Page.PNG)

Introduces the project and its analytical scope.

### 2. Executive Overview

![Executive Overview](Dashboard-Screenshots/02_Executive_Overview.PNG)

Provides a consolidated view of business performance through:

- Total Sales and Total Profit
- Total Orders and Profit Margin
- Late Delivery Percentage
- Sales trends over time
- Top-performing markets
- Product category profitability
- Order distribution by delivery status

### 3. Supply Chain and Delivery Analysis

![Supply Chain Analysis](Dashboard-Screenshots/03_Supply_Chain_Analysis.PNG)

Evaluates operational and logistics performance through:

- Average Shipping Days
- On-Time and Late Delivery Rates
- Regional delivery performance
- Delivery performance by shipping mode
- Delivery status distribution

### 4. Customer and Product Analytics

![Customer and Product Analytics](Dashboard-Screenshots/04_Customer_Product_Analytics.PNG)

Explores customer purchasing patterns and product performance through:

- Total and Repeat Customers
- Average Order Value
- Average Discount Amount
- Customer Segmentation
- Product and Category Profitability
- Discount versus Profitability Analysis

### 5. Cohort and Retention Analytics

![Cohort and Retention Analytics](Dashboard-Screenshots/05_Cohort_Retention_Analytics.PNG)

Examines customer engagement and retention through:

- Monthly Active Customers
- Customer Type Segmentation
- Repeat Customer Percentage
- Repeat Purchase Behaviour by Delivery Experience
- Monthly Cohort Retention Analysis

## SQL Analysis

The project includes two SQL scripts containing core and advanced business analytics queries.

### 1. Supply Chain Analytics

File: `SQL/dataco_supply_chain_analysis.sql`

Covers:

- Data exploration and validation
- Sales and profitability analysis
- Delivery status analysis
- Late delivery analysis by region
- Shipping mode performance
- Product category performance
- Market and customer segment analysis
- Monthly sales trends
- Discount and profitability analysis

### 2. Product and Customer Analytics

File: `SQL/dataco_product_analytics_queries.sql`

Covers:

- Customer segmentation
- Monthly cohort retention
- Cumulative sales and month-over-month growth
- Product profitability ranking
- Discount exposure and repeat purchasing
- Delivery experience and repeat purchasing
- Market performance analysis

## Key Business Insights

The analysis of the DataCo Smart Supply Chain dataset revealed several business observations across sales, profitability, delivery performance and customer behaviour.

### 1. Sales and Profitability
- The business recorded approximately **$37 million in total sales** and **$4 million in total profit**.
- The overall reported profit margin was **10.78%**.
- Europe and LATAM were the leading markets by sales.
- Fishing was the highest-profit category in the displayed product category comparison.

### 2. Supply Chain and Delivery Performance
- Approximately **54.82% of orders were classified as late deliveries**, highlighting delivery performance as an important operational concern.
- Average shipping duration was **3.50 days**.
- Western Europe and Central America recorded relatively high late-order volumes in the regional comparison.
- Same Day shipping showed a 49.26% on-time delivery rate, compared with 19.20% for Second Class and 19.10% for Standard Class.

### 3. Customer and Product Analytics
- The analysis covered approximately **21,000 customers**, including around **12,000 repeat customers**.
- The reported average order value was **$559**.
- Fishing, Cleats and Camping & Hiking were among the leading categories by displayed profitability.
- Customer-segment analysis showed that the Customer segment contributed the highest sales, followed by Corporate and Home Office.

### 4. Customer Retention and Purchasing Behaviour
- Approximately **57% of customers were repeat customers**.
- Average orders per customer were approximately **3**.
- Customer segmentation identified approximately 9,000 one-time buyers, 8,000 repeat buyers and 4,000 loyal customers.
- Customers with on-time delivery experience showed a 72.72% repeat-customer percentage, compared with 69.50% among customers with late delivery experience.

### Business Implications

The findings highlight opportunities to investigate delivery inefficiencies, improve regional logistics performance, understand category-level profitability and strengthen customer retention.

The comparison of repeat purchasing across delivery experiences also provides a useful starting point for investigating the relationship between delivery performance and customer loyalty.

## Key Business Areas Explored

| Business Area | Analytical Focus |
|---|---|
| Sales Performance | Sales trends, profitability and market contribution |
| Operational Efficiency | Delivery delays and shipping performance |
| Product Analytics | Product profitability and discount patterns |
| Customer Analytics | Customer segmentation and repeat purchasing |
| Retention Analytics | Cohort analysis and customer retention |

## Repository Structure

```text
DataCo-Supply-Chain-Analytics/
│
├── SQL/
│   ├── README.md
│   ├── dataco_supply_chain_analysis.sql
│   └── dataco_product_analytics_queries.sql
│
├── PowerBI/
│   ├── README.md
│   └── DataCo_Supply_Chain_Analytics.pbix
│
├── Dashboard-Screenshots/
│   ├── README.md
│   ├── 01_Cover_Page.PNG
│   ├── 02_Executive_Overview.PNG
│   ├── 03_Supply_Chain_Analysis.PNG
│   ├── 04_Customer_Product_Analytics.PNG
│   └── 05_Cohort_Retention_Analytics.PNG
│
└── README.md
```

## How to Explore the Project

1. Browse the SQL folder to explore the analytical queries.
2. Open the Power BI folder to access the `.pbix` report.
3. Browse Dashboard-Screenshots to preview the report pages.
4. Review the SQL README files for additional documentation.

## Project Objective

This project demonstrates the application of SQL, PostgreSQL and Power BI to solve business-oriented analytical problems involving supply chain operations, commercial performance, product profitability and customer retention.

**Skills Demonstrated:** SQL, PostgreSQL, Data Analysis, Data Transformation, Business Analytics, Customer Analytics, Product Analytics, Supply Chain Analytics, Cohort Analysis and Power BI.
