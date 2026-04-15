-- Cohort Analysis using first purchase month

WITH customer_orders AS (
    SELECT
        o.customer_id,
        o.order_date,
        ROW_NUMBER() OVER (
            PARTITION BY o.customer_id
            ORDER BY o.order_date
        ) AS rn
    FROM orders o
),

first_purchase AS (
    SELECT
        customer_id,
        order_date AS first_purchase_date,
        DATE_TRUNC('month', order_date) AS cohort_month
    FROM customer_orders
    WHERE rn = 1
),

cohort_size AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_customers
    FROM first_purchase
    GROUP BY cohort_month
),

repeat_purchases AS (
    SELECT
        fp.cohort_month,
        fp.customer_id,
        MIN(o.order_date) FILTER (
            WHERE o.order_date > fp.first_purchase_date
        ) AS repeat_date,
        fp.first_purchase_date
    FROM first_purchase fp
    JOIN orders o
        ON fp.customer_id = o.customer_id
    GROUP BY fp.cohort_month, fp.customer_id, fp.first_purchase_date
),

retention_flags AS (
    SELECT
        cohort_month,
        customer_id,
        CASE WHEN repeat_date <= first_purchase_date + INTERVAL '30 day' THEN 1 ELSE 0 END AS retained_30d,
        CASE WHEN repeat_date <= first_purchase_date + INTERVAL '60 day' THEN 1 ELSE 0 END AS retained_60d,
        CASE WHEN repeat_date <= first_purchase_date + INTERVAL '90 day' THEN 1 ELSE 0 END AS retained_90d
    FROM repeat_purchases
)

SELECT
    cs.cohort_month,
    cs.cohort_customers,
    ROUND(AVG(r.retained_30d)::numeric * 100, 2) AS retention_30d_pct,
    ROUND(AVG(r.retained_60d)::numeric * 100, 2) AS retention_60d_pct,
    ROUND(AVG(r.retained_90d)::numeric * 100, 2) AS retention_90d_pct
FROM cohort_size cs
JOIN retention_flags r
    ON cs.cohort_month = r.cohort_month
GROUP BY cs.cohort_month, cs.cohort_customers
ORDER BY cs.cohort_month;