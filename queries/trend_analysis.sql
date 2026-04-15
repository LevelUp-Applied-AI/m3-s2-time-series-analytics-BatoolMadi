-- =========================================
-- TREND ANALYSIS
-- Moving averages using window frames
-- =========================================

WITH daily_metrics AS (
    SELECT
        DATE(o.order_date) AS order_day,

        SUM(oi.quantity * oi.unit_price) AS daily_revenue,

        COUNT(DISTINCT o.order_id) AS daily_orders

    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY DATE(o.order_date)
)

SELECT
    order_day,
    daily_revenue,
    daily_orders,

    -- 7-day moving average revenue
    AVG(daily_revenue) OVER (
        ORDER BY order_day
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS revenue_7d_ma,

    -- 30-day moving average revenue
    AVG(daily_revenue) OVER (
        ORDER BY order_day
        ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ) AS revenue_30d_ma,

    -- 7-day moving average orders
    AVG(daily_orders) OVER (
        ORDER BY order_day
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS orders_7d_ma

FROM daily_metrics
ORDER BY order_day;