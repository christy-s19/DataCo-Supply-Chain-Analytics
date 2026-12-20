-- =========================================
-- DATACO SUPPLY CHAIN ANALYTICS PROJECT
-- PostgreSQL + Power BI
-- =========================================


-- =========================================
-- 1. CHECK RAW DATA
-- =========================================

SELECT COUNT(*) 
FROM dataco_raw;

SELECT *
FROM dataco_raw
LIMIT 5;


-- =========================================
-- 2. CREATE CLEAN ANALYSIS TABLE
-- =========================================

CREATE TABLE dataco_clean AS
SELECT
    "Type",

    CAST("Days for shipping (real)" AS INT) AS real_shipping_days,

    CAST("Days for shipment (scheduled)" AS INT) AS scheduled_shipping_days,

    CAST("Benefit per order" AS NUMERIC) AS benefit_per_order,

    CAST("Sales per customer" AS NUMERIC) AS sales_per_customer,

    "Delivery Status",

    CAST("Late_delivery_risk" AS INT) AS late_delivery_risk,

    "Category Name",

    "Customer City",
    "Customer Country",
    "Customer Segment",

    "Market",

    "Order City",
    "Order Country",

    TO_TIMESTAMP("Order Date (DateOrders)", 'MM/DD/YYYY HH24:MI')
        AS order_date,

    CAST("Order Item Discount" AS NUMERIC) AS order_item_discount,

    CAST("Order Item Profit Ratio" AS NUMERIC)
        AS order_item_profit_ratio,

    CAST("Order Item Quantity" AS INT)
        AS order_item_quantity,

    CAST("Sales" AS NUMERIC) AS sales,

    CAST("Order Item Total" AS NUMERIC)
        AS order_item_total,

    CAST("Order Profit Per Order" AS NUMERIC)
        AS order_profit_per_order,

    "Order Region",
    "Order State",
    "Order Status",

    "Product Name",

    CAST("Product Price" AS NUMERIC)
        AS product_price,

    "Shipping Mode"

FROM dataco_raw;


-- =========================================
-- 3. VERIFY CLEAN TABLE
-- =========================================

SELECT *
FROM dataco_clean
LIMIT 5;


-- =========================================
-- 4. BASIC KPI ANALYSIS
-- =========================================

SELECT
    ROUND(AVG(order_profit_per_order),2) AS avg_profit_per_order,
    ROUND(AVG(sales),2) AS avg_sales,
    ROUND(AVG(real_shipping_days),2) AS avg_shipping_days
FROM dataco_clean;


-- =========================================
-- 5. DELIVERY STATUS ANALYSIS
-- =========================================

SELECT
    "Delivery Status",
    COUNT(*) AS total_orders
FROM dataco_clean
GROUP BY "Delivery Status"
ORDER BY total_orders DESC;


-- =========================================
-- 6. SHIPPING MODE VS DELIVERY STATUS
-- =========================================

SELECT
    "Shipping Mode",
    "Delivery Status",
    COUNT(*) AS total_orders
FROM dataco_clean
GROUP BY "Shipping Mode", "Delivery Status"
ORDER BY total_orders DESC;


-- =========================================
-- 7. LATE DELIVERIES BY REGION
-- =========================================

SELECT
    "Order Region",
    COUNT(*) AS late_orders
FROM dataco_clean
WHERE "Delivery Status" = 'Late delivery'
GROUP BY "Order Region"
ORDER BY late_orders DESC
LIMIT 10;


-- =========================================
-- 8. DELIVERY STATUS VS PROFITABILITY
-- =========================================

SELECT
    "Delivery Status",
    ROUND(AVG(order_profit_per_order),2) AS avg_profit
FROM dataco_clean
GROUP BY "Delivery Status"
ORDER BY avg_profit DESC;


-- =========================================
-- 9. CATEGORY PERFORMANCE ANALYSIS
-- =========================================

SELECT
    "Category Name",
    ROUND(SUM(sales),2) AS total_sales,
    ROUND(SUM(order_profit_per_order),2) AS total_profit
FROM dataco_clean
GROUP BY "Category Name"
ORDER BY total_sales DESC
LIMIT 10;


-- =========================================
-- 10. MARKET PERFORMANCE ANALYSIS
-- =========================================

SELECT
    "Market",
    ROUND(SUM(sales),2) AS total_sales,
    ROUND(SUM(order_profit_per_order),2) AS total_profit
FROM dataco_clean
GROUP BY "Market"
ORDER BY total_sales DESC;


-- =========================================
-- 11. CUSTOMER SEGMENT ANALYSIS
-- =========================================

SELECT
    "Customer Segment",
    COUNT(*) AS total_orders,
    ROUND(SUM(sales),2) AS total_sales,
    ROUND(SUM(order_profit_per_order),2) AS total_profit
FROM dataco_clean
GROUP BY "Customer Segment"
ORDER BY total_sales DESC;


-- =========================================
-- 12. LOW PROFIT MARGIN CATEGORIES
-- =========================================

SELECT
    "Category Name",
    ROUND(SUM(sales),2) AS total_sales,
    ROUND(SUM(order_profit_per_order),2) AS total_profit,
    ROUND(
        SUM(order_profit_per_order) / SUM(sales) * 100,
        2
    ) AS profit_margin_percent
FROM dataco_clean
GROUP BY "Category Name"
ORDER BY profit_margin_percent ASC;


-- =========================================
-- 13. TOP PROFITABLE CATEGORIES
-- =========================================

SELECT
    "Category Name",
    ROUND(SUM(sales),2) AS total_sales,
    ROUND(SUM(order_profit_per_order),2) AS total_profit,
    ROUND(
        SUM(order_profit_per_order) / SUM(sales) * 100,
        2
    ) AS profit_margin_percent
FROM dataco_clean
GROUP BY "Category Name"
ORDER BY total_profit DESC
LIMIT 10;


-- =========================================
-- 14. SALES VS LATE DELIVERIES BY REGION
-- =========================================

SELECT
    "Order Region",
    ROUND(SUM(sales),2) AS total_sales,
    COUNT(*) AS late_orders
FROM dataco_clean
WHERE "Delivery Status" = 'Late delivery'
GROUP BY "Order Region"
ORDER BY late_orders DESC
LIMIT 10;


-- =========================================
-- 15. SHIPPING MODE PERFORMANCE
-- =========================================

SELECT
    "Shipping Mode",
    COUNT(*) AS total_orders,
    SUM(late_delivery_risk) AS late_orders,
    ROUND(
        SUM(late_delivery_risk)::numeric
        / COUNT(*) * 100,
        2
    ) AS late_delivery_percent
FROM dataco_clean
GROUP BY "Shipping Mode"
ORDER BY late_delivery_percent DESC;


-- =========================================
-- 16. MONTHLY SALES & PROFIT TREND
-- =========================================

SELECT
    DATE_TRUNC('month', order_date) AS month,
    ROUND(SUM(sales),2) AS total_sales,
    ROUND(SUM(order_profit_per_order),2) AS total_profit,
    COUNT(*) AS total_orders
FROM dataco_clean
GROUP BY month
ORDER BY month;


-- =========================================
-- 17. DISCOUNT ANALYSIS
-- =========================================

SELECT
    ROUND(AVG(order_item_discount),2) AS avg_discount,
    ROUND(AVG(sales),2) AS avg_sales,
    ROUND(AVG(order_profit_per_order),2) AS avg_profit
FROM dataco_clean;


-- =========================================
-- 18. DISCOUNT BUCKET ANALYSIS
-- =========================================

SELECT
    CASE
        WHEN order_item_discount <= 10 THEN '0-10%'
        WHEN order_item_discount <= 20 THEN '11-20%'
        WHEN order_item_discount <= 30 THEN '21-30%'
        ELSE '30%+'
    END AS discount_bucket,

    COUNT(*) AS total_orders,

    ROUND(AVG(sales),2) AS avg_sales,

    ROUND(AVG(order_profit_per_order),2) AS avg_profit

FROM dataco_clean

GROUP BY discount_bucket

ORDER BY discount_bucket;


-- =========================================
-- 19. PROFIT MARGIN VS DISCOUNT
-- =========================================

SELECT
    CASE
        WHEN order_item_discount <= 10 THEN '0-10%'
        WHEN order_item_discount <= 20 THEN '11-20%'
        WHEN order_item_discount <= 30 THEN '21-30%'
        ELSE '30%+'
    END AS discount_bucket,

    ROUND(AVG(sales),2) AS avg_sales,

    ROUND(AVG(order_profit_per_order),2) AS avg_profit,

    ROUND(
        AVG(order_profit_per_order)
        / AVG(sales) * 100,
        2
    ) AS profit_margin_percent

FROM dataco_clean

GROUP BY discount_bucket

ORDER BY discount_bucket;

drop table dataco_clean;

-- =========================================
-- RECREATE CLEAN TABLE WITH CUSTOMER & ORDER IDS
-- =========================================



CREATE TABLE dataco_clean AS
SELECT
    "Type",

    CAST("Days for shipping (real)" AS INT)
        AS real_shipping_days,

    CAST("Days for shipment (scheduled)" AS INT)
        AS scheduled_shipping_days,

    CAST("Benefit per order" AS NUMERIC)
        AS benefit_per_order,

    CAST("Sales per customer" AS NUMERIC)
        AS sales_per_customer,

    "Delivery Status",

    CAST("Late_delivery_risk" AS INT)
        AS late_delivery_risk,

    "Category Name",

    "Customer City",
    "Customer Country",
    "Customer Segment",

    -- NEW IMPORTANT COLUMNS
    "Order Customer Id",
    "Order Id",

    "Market",

    "Order City",
    "Order Country",

    TO_TIMESTAMP(
        "Order Date (DateOrders)",
        'MM/DD/YYYY HH24:MI'
    ) AS order_date,

    CAST("Order Item Discount" AS NUMERIC)
        AS order_item_discount,

    CAST("Order Item Profit Ratio" AS NUMERIC)
        AS order_item_profit_ratio,

    CAST("Order Item Quantity" AS INT)
        AS order_item_quantity,

    CAST("Sales" AS NUMERIC)
        AS sales,

    CAST("Order Item Total" AS NUMERIC)
        AS order_item_total,

    CAST("Order Profit Per Order" AS NUMERIC)
        AS order_profit_per_order,

    "Order Region",
    "Order State",
    "Order Status",

    "Product Name",

    CAST("Product Price" AS NUMERIC)
        AS product_price,

    "Shipping Mode"

FROM dataco_raw;

SELECT *
FROM dataco_clean
LIMIT 5;
