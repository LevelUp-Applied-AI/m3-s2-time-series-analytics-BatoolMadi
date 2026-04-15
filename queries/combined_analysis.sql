-- =========================================
-- COMBINED ANALYSIS
-- Multiple window functions
-- =========================================

-- =========================================
-- Query 1:
-- Monthly revenue by customer segment
-- Growth + Running Total
-- =========================================

WITH monthly_segment_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,
        c.segment,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY 1,2
)

SELECT
    month,
    segment,
    revenue,

    -- previous month revenue
    LAG(revenue) OVER (
        PARTITION BY segment
        ORDER BY month
    ) AS prev_month_revenue,

    -- growth rate
    ROUND(
        (revenue - LAG(revenue) OVER (
            PARTITION BY segment
            ORDER BY month
        )) * 100.0
        / NULLIF(LAG(revenue) OVER (
            PARTITION BY segment
            ORDER BY month
        ),0),
    2) AS growth_percent,

    -- running total
    SUM(revenue) OVER (
        PARTITION BY segment
        ORDER BY month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_revenue

FROM monthly_segment_revenue
ORDER BY segment, month;

-- =========================================
-- Query 2:
-- Category revenue share + moving average
-- =========================================

WITH category_daily AS (
    SELECT
        DATE(o.order_date) AS day,
        p.category,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    WHERE o.status = 'completed'
    GROUP BY 1,2
),

category_share AS (
    SELECT
        day,
        category,
        revenue,

        SUM(revenue) OVER (PARTITION BY day) AS total_daily_revenue
    FROM category_daily
)

SELECT
    day,
    category,
    revenue,

    ROUND(
        revenue * 100.0 / total_daily_revenue,
        2
    ) AS revenue_share_percent,

    AVG(revenue) OVER (
        PARTITION BY category
        ORDER BY day
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS revenue_7day_ma

FROM category_share
ORDER BY category, day;