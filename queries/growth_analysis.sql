-- ============================================
-- Growth Analysis using LAG / LEAD
-- ============================================

-- ===============================
-- 1. Monthly Revenue + Orders
-- ===============================

WITH monthly_metrics AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,
        SUM(oi.quantity * oi.unit_price) AS revenue,
        COUNT(DISTINCT o.order_id) AS orders
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY 1
),

monthly_growth AS (
    SELECT
        month,
        revenue,
        orders,

        LAG(revenue) OVER (ORDER BY month) AS prev_revenue,
        LAG(orders) OVER (ORDER BY month) AS prev_orders
    FROM monthly_metrics
)

SELECT
    month,
    revenue,
    orders,

    ROUND(
        ((revenue - prev_revenue) / prev_revenue) * 100,
        2
    ) AS revenue_mom_growth_pct,

    ROUND(
        ((orders - prev_orders) / prev_orders) * 100,
        2
    ) AS orders_mom_growth_pct

FROM monthly_growth
ORDER BY month;



-- ===============================
-- 2. Quarterly Revenue Growth
-- ===============================

WITH quarterly_revenue AS (
    SELECT
        DATE_TRUNC('quarter', o.order_date) AS quarter,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY 1
),

quarter_growth AS (
    SELECT
        quarter,
        revenue,
        LAG(revenue) OVER (ORDER BY quarter) AS prev_quarter_revenue
    FROM quarterly_revenue
)

SELECT
    quarter,
    revenue,

    ROUND(
        ((revenue - prev_quarter_revenue) / prev_quarter_revenue) * 100,
        2
    ) AS revenue_qoq_growth_pct

FROM quarter_growth
ORDER BY quarter;