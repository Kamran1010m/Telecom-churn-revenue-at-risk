-- 01_create_and_validate.sql
-- Project: Telecom Churn & Revenue at Risk
-- Source: UCI Iranian Churn dataset (CC BY 4.0), cleaned in notebooks/01_data_quality.ipynb
-- Schema: TELECOM (Oracle 18c XE, PDB XEPDB1)

-- 1. Target table (data loaded via SQL Developer Import Data from data/processed/customer_churn_clean.csv)
CREATE TABLE customer_churn (
    call_failure            NUMBER(5),
    complains               NUMBER(1),
    subscription_length     NUMBER(5),
    charge_amount           NUMBER(2),
    seconds_of_use          NUMBER(10),
    frequency_of_use        NUMBER(6),
    frequency_of_sms        NUMBER(6),
    distinct_called_numbers NUMBER(5),
    age_group               NUMBER(1),
    tariff_plan             NUMBER(1),
    status                  NUMBER(1),
    age                     NUMBER(3),
    customer_value          NUMBER(12,3),
    churn                   NUMBER(1)
);

-- 2. Reconciliation with Python output (expected: 2850 rows, 446 churned, 15.65%)
SELECT COUNT(*)                     AS total_rows,
       SUM(churn)                   AS churned,
       ROUND(AVG(churn) * 100, 2)   AS churn_rate_pct
FROM customer_churn;