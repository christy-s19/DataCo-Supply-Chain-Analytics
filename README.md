# DataCo Smart Supply Chain Analytics

An end-to-end business analytics project analysing supply chain operations, sales performance, product profitability, customer behaviour, delivery efficiency and customer retention using the DataCo Smart Supply Chain dataset.

## Project Overview

This project uses SQL, PostgreSQL and Power BI to transform raw supply chain data into actionable business insights.

The objective is to understand operational performance, identify delivery inefficiencies, evaluate product and customer profitability, and analyse customer purchasing and retention patterns.

## Technology Stack

- **Database:** PostgreSQL
- **SQL Environment:** pgAdmin 4
- **Data Visualisation:** Microsoft Power BI
- **Data Preparation:** SQL and Power Query
- **Version Control:** Git and GitHub

## Dashboard Pages

### 1. Executive Overview

![Executive Overview](Dashboard-Screenshots/02_Executive_Overview.PNG)

Provides a high-level view of business performance through:
- Total Sales and Total Profit
- Total Orders and Profit Margin
- Late Delivery Percentage
- Sales trends over time
- Top-performing markets
- Most profitable product categories
- Order distribution by delivery status

### 2. Supply Chain and Delivery Analysis

![Supply Chain Analysis](Dashboard-Screenshots/03_Supply_Chain_Analysis.PNG)

Evaluates logistics and delivery performance through:
- Average Shipping Days
- On-Time and Late Delivery Rates
- Region-wise delivery performance
- Delivery performance by shipping mode
- Delivery status distribution

### 3. Customer and Product Analytics

![Customer and Product Analytics](Dashboard-Screenshots/04_Customer_Product_Analytics.PNG)

Explores customer purchasing behaviour and product performance through:
- Total and Repeat Customers
- Average Order Value
- Average Discount Amount
- Customer Segment Performance
- Product and Category Profitability
- Discount versus Profitability Analysis

### 4. Cohort and Retention Analytics

![Cohort and Retention Analytics](Dashboard-Screenshots/05_Cohort_Retention_Analytics.PNG)

Analyses customer engagement and retention through:
- Monthly Active Customers
- Customer Type Segmentation
- Repeat Customer Percentage
- Repeat Customer Behaviour by Delivery Experience
- Monthly Cohort Retention Analysis

### 5. Cover Page

![Project Cover](Dashboard-Screenshots/01_Cover_Page.PNG)

## SQL Analysis

PostgreSQL was used to perform business-oriented analysis, including:

- Sales and profitability analysis
- Customer segmentation based on purchasing behaviour
- Product profitability ranking
- Monthly sales trends and running totals
- Month-over-month sales growth
- Customer cohort and retention analysis

The SQL scripts are available in the `SQL` folder.

## Key Business Areas Explored

1. **Sales Performance:** Understanding sales trends, profitability and market contribution.
2. **Operational Efficiency:** Identifying delivery delays and evaluating shipping performance.
3. **Product Performance:** Analysing category-level profitability and discount patterns.
4. **Customer Behaviour:** Understanding repeat purchases and customer segmentation.
5. **Customer Retention:** Measuring customer activity and retention across acquisition cohorts.

## Repository Structure

```text
DataCo-Supply-Chain-Analytics/
│
├── SQL/
│   ├── README.md
|   ├── dataco_supply_chain_analysis.sql
│   └── dataco_product_analytics_queries.sql
│
├── PowerBI/
|   ├── README.md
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

## Project Objective

To demonstrate practical business analytics capabilities by combining SQL-based data analysis with interactive Power BI reporting to derive insights into supply chain operations, commercial performance and customer retention.
