-- =========================================================
-- DATACO SMART SUPPLY CHAIN ANALYTICS
-- PostgreSQL | Advanced Product & Customer Analytics
-- Queries 20-26
--
-- Uses the EXISTING dataco_clean table.
-- Does not create, drop, truncate, or alter any table.
-- Does not modify dataco_cohort_retention.
--
-- Important:
-- dataco_clean is at order-item grain. Customer and order
-- metrics are aggregated at the appropriate level.
-- =========================================================


-- =========================================================
-- 20. CUSTOMER SEGMENTATION BY ORDER BEHAVIOUR
-- =========================================================

WITH customer_metrics AS (
    SELECT
        "Order Customer Id",
        COUNT(DISTINCT "Order Id") AS total_orders,
        SUM(sales) AS total_revenue
    FROM dataco_clean
    GROUP BY "Order Customer Id"
),
customer_segments AS (
    SELECT
        "Order Customer Id",
        total_orders,
        total_revenue,
        CASE
            WHEN total_orders = 1 THEN 'One-Time Buyer'
            WHEN total_orders BETWEEN 2 AND 5 THEN 'Repeat Buyer'
            ELSE 'Loyal Customer'
        END AS customer_type
    FROM customer_metrics
)
SELECT
    customer_type,
    COUNT(*) AS total_customers,
    ROUND(AVG(total_orders), 2) AS avg_orders_per_customer,
    ROUND(AVG(total_revenue), 2) AS avg_customer_revenue,
    ROUND(SUM(total_revenue), 2) AS total_revenue
FROM customer_segments
GROUP BY customer_type
ORDER BY total_customers DESC;


-- =========================================================
-- 21. MONTHLY CUSTOMER COHORT RETENTION
-- =========================================================
-- Month offset uses year*12 + month to handle year boundaries.
-- This query does not replace or alter an existing cohort view.

WITH first_order AS (
    SELECT
        "Order Customer Id",
        DATE_TRUNC('month', MIN(order_date))::date AS cohort_month
    FROM dataco_clean
    GROUP BY "Order Customer Id"
),
customer_activity AS (
    SELECT DISTINCT
        d."Order Customer Id",
        f.cohort_month,
        DATE_TRUNC('month', d.order_date)::date AS activity_month
    FROM dataco_clean d
    JOIN first_order f
      ON d."Order Customer Id" = f."Order Customer Id"
),
cohort_activity AS (
    SELECT
        cohort_month,
        (
            EXTRACT(YEAR FROM activity_month)::int
            - EXTRACT(YEAR FROM cohort_month)::int
        ) * 12
        + (
            EXTRACT(MONTH FROM activity_month)::int
            - EXTRACT(MONTH FROM cohort_month)::int
        ) AS months_since_first_order,
        COUNT(DISTINCT "Order Customer Id") AS active_customers
    FROM customer_activity
    GROUP BY cohort_month, activity_month
),
cohort_size AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT "Order Customer Id") AS cohort_size
    FROM first_order
    GROUP BY cohort_month
)
SELECT
    a.cohort_month,
    a.months_since_first_order,
    c.cohort_size,
    a.active_customers,
    ROUND(
        a.active_customers::numeric / NULLIF(c.cohort_size, 0) * 100,
        2
    ) AS retention_pct
FROM cohort_activity a
JOIN cohort_size c
  ON a.cohort_month = c.cohort_month
WHERE a.months_since_first_order BETWEEN 0 AND 6
ORDER BY a.cohort_month, a.months_since_first_order;


-- =========================================================
-- 22. MONTHLY SALES TREND & CUMULATIVE SALES
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        DATE_TRUNC('month', MIN(order_date))::date AS order_month,
        SUM(sales) AS order_sales,
        MAX(order_profit_per_order) AS order_profit
    FROM dataco_clean
    GROUP BY "Order Id"
),
monthly_metrics AS (
    SELECT
        order_month,
        SUM(order_sales) AS monthly_sales,
        SUM(order_profit) AS monthly_profit,
        COUNT(*) AS total_orders
    FROM order_level
    GROUP BY order_month
)
SELECT
    order_month,
    ROUND(monthly_sales, 2) AS monthly_sales,
    ROUND(monthly_profit, 2) AS monthly_profit,
    total_orders,
    ROUND(
        SUM(monthly_sales) OVER (ORDER BY order_month),
        2
    ) AS cumulative_sales,
    ROUND(
        (
            monthly_sales
            - LAG(monthly_sales) OVER (ORDER BY order_month)
        )
        / NULLIF(
            LAG(monthly_sales) OVER (ORDER BY order_month),
            0
        ) * 100,
        2
    ) AS mom_sales_growth_pct
FROM monthly_metrics
ORDER BY order_month;


-- =========================================================
-- 23. PRODUCT PROFITABILITY RANKING WITHIN CATEGORY
-- =========================================================
-- Estimated item profit is calculated using item total *
-- item profit ratio. It is not the repeated order-level profit.

WITH product_metrics AS (
    SELECT
        "Category Name",
        "Product Name",
        SUM(order_item_total) AS total_item_sales,
        SUM(order_item_total * order_item_profit_ratio)
            AS estimated_product_profit
    FROM dataco_clean
    GROUP BY "Category Name", "Product Name"
),
product_ranking AS (
    SELECT
        "Category Name",
        "Product Name",
        total_item_sales,
        estimated_product_profit,
        ROUND(
            estimated_product_profit / NULLIF(total_item_sales, 0) * 100,
            2
        ) AS estimated_profit_margin_pct,
        RANK() OVER (
            PARTITION BY "Category Name"
            ORDER BY estimated_product_profit DESC
        ) AS product_rank
    FROM product_metrics
)
SELECT *
FROM product_ranking
ORDER BY "Category Name", product_rank;


-- =========================================================
-- 24. DISCOUNT AMOUNT EXPOSURE VS REPEAT PURCHASE
-- =========================================================
-- The existing clean table has order_item_discount (amount),
-- not order_item_discount_rate. Buckets below are amounts,
-- not discount percentages. Customers may appear in multiple
-- buckets if they purchased items with different discounts.

WITH customer_orders AS (
    SELECT
        "Order Customer Id",
        COUNT(DISTINCT "Order Id") AS total_orders
    FROM dataco_clean
    GROUP BY "Order Customer Id"
),
discount_buckets AS (
    SELECT DISTINCT
        "Order Customer Id",
        CASE
            WHEN order_item_discount < 10 THEN 'Below 10'
            WHEN order_item_discount < 20 THEN '10 to below 20'
            WHEN order_item_discount < 30 THEN '20 to below 30'
            ELSE '30 and above'
        END AS discount_amount_bucket
    FROM dataco_clean
),
customer_discount_exposure AS (
    SELECT
        d."Order Customer Id",
        d.discount_amount_bucket,
        c.total_orders
    FROM discount_buckets d
    JOIN customer_orders c
      ON d."Order Customer Id" = c."Order Customer Id"
)
SELECT
    discount_amount_bucket,
    COUNT(DISTINCT "Order Customer Id") AS total_customers,
    COUNT(DISTINCT "Order Customer Id")
        FILTER (WHERE total_orders > 1) AS repeat_customers,
    ROUND(
        COUNT(DISTINCT "Order Customer Id")
            FILTER (WHERE total_orders > 1)::numeric
        / NULLIF(COUNT(DISTINCT "Order Customer Id"), 0) * 100,
        2
    ) AS repeat_customer_pct
FROM customer_discount_exposure
GROUP BY discount_amount_bucket
ORDER BY discount_amount_bucket;


-- =========================================================
-- 25. DELIVERY EXPERIENCE VS CUSTOMER REPEAT PURCHASE
-- =========================================================
-- Customers may appear in both delivery groups if they have
-- experienced both delivery outcomes. This is an association,
-- not evidence that delivery status caused repeat purchasing.

WITH customer_order_counts AS (
    SELECT
        "Order Customer Id",
        COUNT(DISTINCT "Order Id") AS total_orders
    FROM dataco_clean
    GROUP BY "Order Customer Id"
),
customer_delivery_experience AS (
    SELECT DISTINCT
        d."Order Customer Id",
        d."Delivery Status",
        c.total_orders
    FROM dataco_clean d
    JOIN customer_order_counts c
      ON d."Order Customer Id" = c."Order Customer Id"
    WHERE d."Delivery Status" IN (
        'Shipping on time',
        'Late delivery'
    )
)
SELECT
    "Delivery Status" AS delivery_experience,
    COUNT(DISTINCT "Order Customer Id") AS total_customers,
    COUNT(DISTINCT "Order Customer Id")
        FILTER (WHERE total_orders > 1) AS repeat_customers,
    ROUND(
        COUNT(DISTINCT "Order Customer Id")
            FILTER (WHERE total_orders > 1)::numeric
        / NULLIF(COUNT(DISTINCT "Order Customer Id"), 0) * 100,
        2
    ) AS repeat_customer_pct
FROM customer_delivery_experience
GROUP BY "Delivery Status"
ORDER BY repeat_customer_pct DESC;


-- =========================================================
-- 26. MARKET OPPORTUNITY & PERFORMANCE ANALYSIS
-- =========================================================

WITH order_level AS (
    SELECT
        "Order Id",
        MAX("Market") AS market,
        SUM(sales) AS order_sales,
        MAX(order_profit_per_order) AS order_profit,
        MAX("Delivery Status") AS delivery_status
    FROM dataco_clean
    GROUP BY "Order Id"
),
market_metrics AS (
    SELECT
        market,
        COUNT(*) AS total_orders,
        SUM(order_sales) AS total_sales,
        SUM(order_profit) AS total_profit,
        COUNT(*) FILTER (
            WHERE delivery_status = 'Late delivery'
        ) AS late_orders
    FROM order_level
    GROUP BY market
)
SELECT
    market,
    total_orders,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(
        total_profit / NULLIF(total_sales, 0) * 100,
        2
    ) AS profit_margin_pct,
    ROUND(
        late_orders::numeric / NULLIF(total_orders, 0) * 100,
        2
    ) AS late_delivery_pct,
    RANK() OVER (ORDER BY total_sales DESC) AS sales_rank
FROM market_metrics
ORDER BY total_sales DESC;


-- =========================================================
-- END OF ADVANCED PRODUCT & CUSTOMER ANALYTICS
-- =========================================================
