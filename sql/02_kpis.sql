-- 02_kpis.sql
-- Project: Telecom Churn & Revenue at Risk
-- Business questions answered with Oracle SQL (schema TELECOM)

-- Q1. Do customers who complain churn more?
SELECT CASE complains WHEN 1 THEN 'Complained' ELSE 'No complaint' END AS segment,
       COUNT(*)                                   AS customers,
       SUM(churn)                                 AS churned,
       ROUND(AVG(churn) * 100, 2)                 AS churn_rate_pct,
       ROUND(SUM(churn) * 100 / SUM(SUM(churn)) OVER (), 1) AS share_of_all_churn_pct
FROM customer_churn
GROUP BY complains
ORDER BY churn_rate_pct DESC;

-- Q2. Are we losing our most valuable customers? (value deciles, 1 = top 10%)
WITH deciles AS (
    SELECT customer_value, churn,
           NTILE(10) OVER (ORDER BY customer_value DESC) AS value_decile
    FROM customer_churn
)
SELECT value_decile,
       COUNT(*)                                  AS customers,
       ROUND(AVG(churn) * 100, 2)                AS churn_rate_pct,
       ROUND(SUM(customer_value * churn))        AS value_lost,
       ROUND(SUM(customer_value * churn) * 100
             / SUM(SUM(customer_value * churn)) OVER (), 1) AS share_of_value_lost_pct
FROM deciles
GROUP BY value_decile
ORDER BY value_decile;

-- Q3. Churn by tariff plan and activity status
SELECT CASE tariff_plan WHEN 1 THEN 'Pay as you go' ELSE 'Contractual' END AS tariff,
       CASE status      WHEN 1 THEN 'Active'        ELSE 'Non-active'  END AS activity,
       COUNT(*)                     AS customers,
       SUM(churn)                   AS churned,
       ROUND(AVG(churn) * 100, 2)   AS churn_rate_pct
FROM customer_churn
GROUP BY tariff_plan, status
ORDER BY churn_rate_pct DESC;