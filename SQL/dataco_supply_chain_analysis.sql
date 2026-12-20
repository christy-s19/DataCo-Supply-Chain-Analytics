-- =========================================================
-- DATACO SMART SUPPLY CHAIN ANALYTICS
-- PostgreSQL | Core Supply Chain Analysis
-- Queries 1-19
--
-- Uses the EXISTING dataco_clean table.
-- Does not create, drop, truncate, or alter any table.
-- Does not modify dataco_cohort_retention.
--
-- Grain note:
-- dataco_clean contains order-item rows. Use DISTINCT Order Id
-- or aggregate to one row per order for order-level metrics.
-- =========================================================


-- =========================================================
-- 1. CHECK RAW DATA
-- =========================================================

SELECT COUNT(*) AS raw_row_count
FROM dataco_raw;

SELECT *
FROM dataco_raw
LIMIT 5;


-- =========================================================
-- 2. CHECK EXISTING CLEAN TABLE
-- =========================================================

SELECT COUNT(*) AS clean_row_count
FROM dataco_clean;

SELECT *
FROM dataco_clean
LIMIT 5;


-- =========================================================
-- 3. VERIFY CLEAN TABLE COUNTS AND DATE RANGE
-- =========================================================

SELECT
    COUNT(*) AS total_order_item_rows,
    COUNT(DISTINCT "Order Id") AS total_orders,
    COUNT(DISTINCT "Order Customer Id") AS total_customers,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date
FROM dataco_clean;


-- =========================================================
-- 4. BASIC BUSINESS KPI ANALYSIS
-- =========================================================
-- Sales is stored at order-item level. Order profit is repeated
-- across item rows, so aggregate it once per order.

WITH order_level AS (
    SELECT
        "Order Id",
        SUM(sales) AS order_sales,
        MAX(order_profit_per_order) AS order_profit,
        MAX(real_shipping_days) AS shipping_days
    FROM dataco_clean
    GROUP BY "Order Id"
)
SELECT
    COUNT(*) AS total_orders,
    ROUND(SUM(order_sales), 2) AS total_sales,
    ROUND(SUM(order_profit), 2) AS total_profit,
    ROUND(AVG(order_profit), 2) AS avg_profit_per_order,
    ROUND(AVG(shipping_days), 2) AS avg_shipping_days,
    ROUND(
        SUM(order_profit) / NULLIF(SUM(order_sales), 0) * 100,
        2
    ) AS profit_margin_pct
FROM order_level;


-- =========================================================
-- 5. DELIVERY STATUS ANALYSIS
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Delivery Status") AS delivery_status
    FROM dataco_clean
    GROUP BY "Order Id"
)
SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*)::numeric / NULLIF(SUM(COUNT(*)) OVER (), 0) * 100,
        2
    ) AS order_share_pct
FROM order_level
GROUP BY delivery_status
ORDER BY total_orders DESC;


-- =========================================================
-- 6. SHIPPING MODE VS DELIVERY STATUS
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Shipping Mode") AS shipping_mode,
        MAX("Delivery Status") AS delivery_status
    FROM dataco_clean
    GROUP BY "Order Id"
)
SELECT
    shipping_mode,
    delivery_status,
    COUNT(*) AS total_orders
FROM order_level
GROUP BY shipping_mode, delivery_status
ORDER BY shipping_mode, total_orders DESC;


-- =========================================================
-- 7. LATE DELIVERIES BY REGION
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Order Region") AS order_region,
        MAX("Delivery Status") AS delivery_status
    FROM dataco_clean
    GROUP BY "Order Id"
)
SELECT
    order_region,
    COUNT(*) AS late_orders
FROM order_level
WHERE delivery_status = 'Late delivery'
GROUP BY order_region
ORDER BY late_orders DESC
LIMIT 10;


-- =========================================================
-- 8. DELIVERY STATUS VS ORDER PROFITABILITY
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Delivery Status") AS delivery_status,
        MAX(order_profit_per_order) AS order_profit
    FROM dataco_clean
    GROUP BY "Order Id"
)
SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    ROUND(AVG(order_profit), 2) AS avg_profit_per_order
FROM order_level
GROUP BY delivery_status
ORDER BY avg_profit_per_order DESC;


-- =========================================================
-- 9. CATEGORY PERFORMANCE ANALYSIS
-- =========================================================
-- Category sales is aggregated from item rows.
-- Estimated item profit = item total * item profit ratio.
-- This is an estimate, not the repeated order-level profit field.

SELECT
    "Category Name",
    ROUND(SUM(order_item_total), 2) AS total_item_sales,
    ROUND(
        SUM(order_item_total * order_item_profit_ratio),
        2
    ) AS estimated_item_profit
FROM dataco_clean
GROUP BY "Category Name"
ORDER BY total_item_sales DESC
LIMIT 10;


-- =========================================================
-- 10. MARKET PERFORMANCE ANALYSIS
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Market") AS market,
        SUM(sales) AS order_sales,
        MAX(order_profit_per_order) AS order_profit
    FROM dataco_clean
    GROUP BY "Order Id"
)
SELECT
    market,
    COUNT(*) AS total_orders,
    ROUND(SUM(order_sales), 2) AS total_sales,
    ROUND(SUM(order_profit), 2) AS total_profit,
    ROUND(
        SUM(order_profit) / NULLIF(SUM(order_sales), 0) * 100,
        2
    ) AS profit_margin_pct
FROM order_level
GROUP BY market
ORDER BY total_sales DESC;


-- =========================================================
-- 11. CUSTOMER SEGMENT ANALYSIS
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Customer Segment") AS customer_segment,
        SUM(sales) AS order_sales,
        MAX(order_profit_per_order) AS order_profit
    FROM dataco_clean
    GROUP BY "Order Id"
)
SELECT
    customer_segment,
    COUNT(*) AS total_orders,
    ROUND(SUM(order_sales), 2) AS total_sales,
    ROUND(SUM(order_profit), 2) AS total_profit
FROM order_level
GROUP BY customer_segment
ORDER BY total_sales DESC;


-- =========================================================
-- 12. LOW PROFIT MARGIN CATEGORIES
-- =========================================================
-- Uses estimated item-level profit to allocate profit to category.

WITH category_metrics AS (
    SELECT
        "Category Name",
        SUM(order_item_total) AS total_item_sales,
        SUM(order_item_total * order_item_profit_ratio)
            AS estimated_item_profit
    FROM dataco_clean
    GROUP BY "Category Name"
)
SELECT
    "Category Name",
    ROUND(total_item_sales, 2) AS total_item_sales,
    ROUND(estimated_item_profit, 2) AS estimated_item_profit,
    ROUND(
        estimated_item_profit / NULLIF(total_item_sales, 0) * 100,
        2
    ) AS estimated_profit_margin_pct
FROM category_metrics
ORDER BY estimated_profit_margin_pct ASC;


-- =========================================================
-- 13. TOP PROFITABLE CATEGORIES
-- =========================================================

WITH category_metrics AS (
    SELECT
        "Category Name",
        SUM(order_item_total) AS total_item_sales,
        SUM(order_item_total * order_item_profit_ratio)
            AS estimated_item_profit
    FROM dataco_clean
    GROUP BY "Category Name"
)
SELECT
    "Category Name",
    ROUND(total_item_sales, 2) AS total_item_sales,
    ROUND(estimated_item_profit, 2) AS estimated_item_profit,
    ROUND(
        estimated_item_profit / NULLIF(total_item_sales, 0) * 100,
        2
    ) AS estimated_profit_margin_pct
FROM category_metrics
ORDER BY estimated_item_profit DESC
LIMIT 10;


-- =========================================================
-- 14. SALES VS LATE DELIVERIES BY REGION
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Order Region") AS order_region,
        MAX("Delivery Status") AS delivery_status,
        SUM(sales) AS order_sales
    FROM dataco_clean
    GROUP BY "Order Id"
)
SELECT
    order_region,
    ROUND(SUM(order_sales), 2) AS total_sales,
    COUNT(*) FILTER (
        WHERE delivery_status = 'Late delivery'
    ) AS late_orders
FROM order_level
GROUP BY order_region
ORDER BY late_orders DESC
LIMIT 10;


-- =========================================================
-- 15. SHIPPING MODE PERFORMANCE
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Shipping Mode") AS shipping_mode,
        MAX("Delivery Status") AS delivery_status
    FROM dataco_clean
    GROUP BY "Order Id"
),
shipping_metrics AS (
    SELECT
        shipping_mode,
        COUNT(*) AS total_orders,
        COUNT(*) FILTER (
            WHERE delivery_status = 'Late delivery'
        ) AS late_orders
    FROM order_level
    GROUP BY shipping_mode
)
SELECT
    shipping_mode,
    total_orders,
    late_orders,
    ROUND(
        late_orders::numeric / NULLIF(total_orders, 0) * 100,
        2
    ) AS late_delivery_pct
FROM shipping_metrics
ORDER BY late_delivery_pct DESC;


-- =========================================================
-- 16. MONTHLY SALES & PROFIT TREND
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        DATE_TRUNC('month', MIN(order_date))::date AS order_month,
        SUM(sales) AS order_sales,
        MAX(order_profit_per_order) AS order_profit
    FROM dataco_clean
    GROUP BY "Order Id"
)
SELECT
    order_month,
    ROUND(SUM(order_sales), 2) AS total_sales,
    ROUND(SUM(order_profit), 2) AS total_profit,
    COUNT(*) AS total_orders
FROM order_level
GROUP BY order_month
ORDER BY order_month;


-- =========================================================
-- 17. DISCOUNT ANALYSIS
-- =========================================================
-- order_item_discount is a discount AMOUNT, not a percentage.

SELECT
    ROUND(AVG(order_item_discount), 2) AS avg_discount_amount,
    ROUND(AVG(sales), 2) AS avg_item_sales,
    ROUND(AVG(order_item_profit_ratio) * 100, 2)
        AS avg_item_profit_ratio_pct
FROM dataco_clean;


-- =========================================================
-- 18. DISCOUNT AMOUNT BUCKET ANALYSIS
-- =========================================================

SELECT
    CASE
        WHEN order_item_discount < 10 THEN 'Below 10'
        WHEN order_item_discount < 20 THEN '10 to below 20'
        WHEN order_item_discount < 30 THEN '20 to below 30'
        ELSE '30 and above'
    END AS discount_amount_bucket,
    COUNT(*) AS total_order_items,
    ROUND(AVG(order_item_total), 2) AS avg_item_total,
    ROUND(AVG(order_item_profit_ratio) * 100, 2)
        AS avg_item_profit_ratio_pct
FROM dataco_clean
GROUP BY 1
ORDER BY discount_amount_bucket;


-- =========================================================
-- 19. PROFIT RATIO VS DISCOUNT AMOUNT
-- =========================================================

SELECT
    CASE
        WHEN order_item_discount < 10 THEN 'Below 10'
        WHEN order_item_discount < 20 THEN '10 to below 20'
        WHEN order_item_discount < 30 THEN '20 to below 30'
        ELSE '30 and above'
    END AS discount_amount_bucket,
    ROUND(AVG(order_item_total), 2) AS avg_item_total,
    ROUND(AVG(order_item_profit_ratio) * 100, 2)
        AS avg_item_profit_ratio_pct,
    COUNT(*) AS total_order_items
FROM dataco_clean
GROUP BY 1
ORDER BY discount_amount_bucket;


-- =========================================================
-- END OF CORE SUPPLY CHAIN ANALYSIS
-- =========================================================
