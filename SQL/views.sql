USE upi_analytics;

-- View 1: Transaction summary for Power BI
CREATE OR REPLACE VIEW vw_transaction_summary AS
SELECT 
    t.transaction_id,
    t.transaction_type,
    t.upi_app,
    t.amount,
    t.transaction_date,
    t.status,
    t.failure_reason,
    u.user_id,
    u.name,
    u.age,
    u.gender,
    u.city,
    u.occupation,
    u.monthly_income,
    m.merchant_name,
    m.category AS merchant_category,
    m.city AS merchant_city,
    m.rating AS merchant_rating
FROM transactions t
JOIN users u ON t.user_id = u.user_id
JOIN merchants m ON t.merchant_id = m.merchant_id;

-- View 2: RFM Segments for Power BI
CREATE OR REPLACE VIEW vw_user_rfm AS
SELECT 
    user_id,
    frequency,
    ROUND(monetary, 0) AS monetary,
    ROUND(avg_transaction_value, 0) AS avg_transaction_value,
    ROUND(failure_rate, 2) AS failure_rate,
    ROUND(upi_usage_pct, 2) AS upi_usage_pct,
    active_months,
    churn_flag,
    CASE 
        WHEN churn_flag = 0 AND frequency >= 20 THEN 'Champion'
        WHEN churn_flag = 0 AND frequency >= 10 THEN 'Loyal User'
        WHEN churn_flag = 0 THEN 'Potential Loyalist'
        WHEN churn_flag = 1 AND frequency >= 10 THEN 'At Risk'
        ELSE 'Churned'
    END AS rfm_segment
FROM (
    SELECT 
        user_id,
        COUNT(transaction_id) AS frequency,
        SUM(amount) AS monetary,
        AVG(amount) AS avg_transaction_value,
        SUM(CASE WHEN status = 'Failed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS failure_rate,
        SUM(CASE WHEN transaction_type = 'UPI' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS upi_usage_pct,
        COUNT(DISTINCT DATE_FORMAT(transaction_date, '%Y-%m')) AS active_months,
        CASE WHEN DATEDIFF('2024-12-31', MAX(transaction_date)) > 90 THEN 1 ELSE 0 END AS churn_flag
    FROM transactions
    GROUP BY user_id
) AS base;

SHOW FULL TABLES WHERE Table_type = 'VIEW';