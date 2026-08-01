USE upi_analytics;

-- Q1: Total Transaction Volume & Value
SELECT 
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 0) AS total_volume_inr,
    ROUND(AVG(amount), 0) AS avg_transaction_value
FROM transactions;

-- Q2: Success vs Failed vs Pending Breakdown
SELECT 
    status,
    COUNT(*) AS count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM transactions), 2) AS percentage
FROM transactions
GROUP BY status
ORDER BY count DESC;

-- Q3: Revenue by Transaction Type
SELECT 
    transaction_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 0) AS total_volume,
    ROUND(AVG(amount), 0) AS avg_amount
FROM transactions
GROUP BY transaction_type
ORDER BY total_volume DESC;

-- Q4: Top 10 Cities by Transaction Volume
SELECT 
    u.city,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 0) AS total_volume
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.city
ORDER BY total_volume DESC
LIMIT 10;

-- Q5: UPI App Market Share
SELECT 
    upi_app,
    COUNT(*) AS transactions,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM transactions WHERE upi_app IS NOT NULL), 2) AS market_share_pct
FROM transactions
WHERE upi_app IS NOT NULL
GROUP BY upi_app
ORDER BY transactions DESC;




-- Q6: Top 10 Merchants by Transaction Volume
SELECT 
    m.merchant_name,
    m.category,
    m.city,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 0) AS total_volume
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
GROUP BY m.merchant_id, m.merchant_name, m.category, m.city
ORDER BY total_volume DESC
LIMIT 10;

-- Q7: Transaction Volume by Merchant Category
SELECT 
    m.category,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 0) AS total_volume,
    ROUND(AVG(t.amount), 0) AS avg_transaction
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
GROUP BY m.category
ORDER BY total_volume DESC;

-- Q8: Monthly Transaction Trend
SELECT 
    DATE_FORMAT(transaction_date, '%Y-%m') AS month,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 0) AS total_volume,
    ROUND(AVG(amount), 0) AS avg_amount
FROM transactions
GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
ORDER BY month;

-- Q9: Revenue by User Occupation
SELECT 
    u.occupation,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 0) AS total_volume,
    ROUND(AVG(t.amount), 0) AS avg_transaction
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.occupation
ORDER BY total_volume DESC;

-- Q10: Gender-wise Transaction Behaviour
SELECT 
    u.gender,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 0) AS total_volume,
    ROUND(AVG(t.amount), 0) AS avg_transaction,
    ROUND(COUNT(t.transaction_id) * 100.0 / (SELECT COUNT(*) FROM transactions), 2) AS pct_of_total
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.gender
ORDER BY total_volume DESC;


-- Q11: Failure Rate by Transaction Type
SELECT 
    transaction_type,
    COUNT(*) AS total,
    SUM(CASE WHEN status = 'Failed' THEN 1 ELSE 0 END) AS failed,
    ROUND(SUM(CASE WHEN status = 'Failed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS failure_rate_pct
FROM transactions
GROUP BY transaction_type
ORDER BY failure_rate_pct DESC;

-- Q12: Most Common Failure Reasons
SELECT 
    failure_reason,
    COUNT(*) AS occurrences,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM transactions WHERE status = 'Failed'), 2) AS pct_of_failures
FROM transactions
WHERE status = 'Failed'
GROUP BY failure_reason
ORDER BY occurrences DESC;

-- Q13: Peak Transaction Hours
SELECT 
    HOUR(transaction_date) AS hour_of_day,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 0) AS total_volume
FROM transactions
GROUP BY HOUR(transaction_date)
ORDER BY total_transactions DESC;


-- Q15 REVISED: City-wise Failure Rate (highest failures first)
SELECT 
    u.city,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(CASE WHEN t.status = 'Failed' THEN 1 ELSE 0 END) AS failed,
    ROUND(SUM(CASE WHEN t.status = 'Failed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS failure_rate_pct
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.city
ORDER BY failure_rate_pct DESC
LIMIT 20;

-- Q15b: Cities with Most "Bank Server Down" Failures
SELECT 
    u.city,
    COUNT(*) AS bank_server_failures
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.failure_reason = 'Bank Server Down'
GROUP BY u.city
ORDER BY bank_server_failures DESC
LIMIT 15;

-- Q15c: Cities with Most "Network Error" Failures
SELECT 
    u.city,
    COUNT(*) AS network_failures
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.failure_reason = 'Network Error'
GROUP BY u.city
ORDER BY network_failures DESC
LIMIT 15;

-- Q16: Monthly Active Users (MAU)
SELECT 
    DATE_FORMAT(transaction_date, '%Y-%m') AS month,
    COUNT(DISTINCT user_id) AS monthly_active_users
FROM transactions
WHERE status = 'Success'
GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
ORDER BY month;

-- Q17: New Users Per Month (First Transaction Date)
SELECT 
    DATE_FORMAT(first_txn_date, '%Y-%m') AS month,
    COUNT(*) AS new_users
FROM (
    SELECT 
        user_id,
        MIN(transaction_date) AS first_txn_date
    FROM transactions
    GROUP BY user_id
) AS first_transactions
GROUP BY DATE_FORMAT(first_txn_date, '%Y-%m')
ORDER BY month;

-- Q18: Repeat vs One-Time Users
SELECT 
    user_type,
    COUNT(*) AS total_users
FROM (
    SELECT 
        user_id,
        CASE 
            WHEN COUNT(*) = 1 THEN 'One-Time User'
            WHEN COUNT(*) BETWEEN 2 AND 10 THEN 'Occasional User'
            WHEN COUNT(*) BETWEEN 11 AND 50 THEN 'Regular User'
            ELSE 'Power User'
        END AS user_type
    FROM transactions
    GROUP BY user_id
) AS user_segments
GROUP BY user_type
ORDER BY total_users DESC;

-- Q19: Average Transactions Per User by City
SELECT 
    u.city,
    COUNT(t.transaction_id) AS total_transactions,
    COUNT(DISTINCT t.user_id) AS total_users,
    ROUND(COUNT(t.transaction_id) / COUNT(DISTINCT t.user_id), 1) AS avg_txn_per_user
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.city
ORDER BY avg_txn_per_user DESC
LIMIT 15;

-- Q20: Peak Hours by Transaction Type
SELECT 
    transaction_type,
    HOUR(transaction_date) AS hour_of_day,
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY transaction_type, HOUR(transaction_date)
ORDER BY transaction_type, total_transactions DESC;

-- Q21: Running Total of Transaction Volume by Month (Cumulative Growth)
SELECT 
    month,
    monthly_volume,
    ROUND(SUM(monthly_volume) OVER (ORDER BY month), 0) AS cumulative_volume,
    ROUND((monthly_volume - LAG(monthly_volume) OVER (ORDER BY month)) * 100.0 / 
          LAG(monthly_volume) OVER (ORDER BY month), 2) AS month_on_month_growth_pct
FROM (
    SELECT 
        DATE_FORMAT(transaction_date, '%Y-%m') AS month,
        ROUND(SUM(amount), 0) AS monthly_volume
    FROM transactions
    WHERE status = 'Success'
    GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
) AS monthly
ORDER BY month;

-- Q22: User RFM Segmentation (Recency, Frequency, Monetary)
SELECT 
    user_id,
    DATEDIFF('2024-12-31', MAX(transaction_date)) AS recency_days,
    COUNT(transaction_id) AS frequency,
    ROUND(SUM(amount), 0) AS monetary,
    CASE 
        WHEN DATEDIFF('2024-12-31', MAX(transaction_date)) <= 30 
             AND COUNT(transaction_id) >= 20 THEN 'Champion'
        WHEN DATEDIFF('2024-12-31', MAX(transaction_date)) <= 60 
             AND COUNT(transaction_id) >= 10 THEN 'Loyal User'
        WHEN DATEDIFF('2024-12-31', MAX(transaction_date)) <= 90 THEN 'Potential Loyalist'
        WHEN DATEDIFF('2024-12-31', MAX(transaction_date)) BETWEEN 91 AND 180 THEN 'At Risk'
        ELSE 'Churned'
    END AS rfm_segment
FROM transactions
WHERE status = 'Success'
GROUP BY user_id
ORDER BY monetary DESC;

-- Q23: RFM Segment Summary
SELECT 
    rfm_segment,
    COUNT(*) AS total_users,
    ROUND(AVG(monetary), 0) AS avg_monetary,
    ROUND(AVG(frequency), 1) AS avg_frequency,
    ROUND(AVG(recency_days), 0) AS avg_recency_days
FROM (
    SELECT 
        user_id,
        DATEDIFF('2024-12-31', MAX(transaction_date)) AS recency_days,
        COUNT(transaction_id) AS frequency,
        ROUND(SUM(amount), 0) AS monetary,
        CASE 
            WHEN DATEDIFF('2024-12-31', MAX(transaction_date)) <= 30 
                 AND COUNT(transaction_id) >= 20 THEN 'Champion'
            WHEN DATEDIFF('2024-12-31', MAX(transaction_date)) <= 60 
                 AND COUNT(transaction_id) >= 10 THEN 'Loyal User'
            WHEN DATEDIFF('2024-12-31', MAX(transaction_date)) <= 90 THEN 'Potential Loyalist'
            WHEN DATEDIFF('2024-12-31', MAX(transaction_date)) BETWEEN 91 AND 180 THEN 'At Risk'
            ELSE 'Churned'
        END AS rfm_segment
    FROM transactions
    WHERE status = 'Success'
    GROUP BY user_id
) AS rfm
GROUP BY rfm_segment
ORDER BY total_users DESC;

-- Q24: Pareto Analysis — Top 20% Merchants Driving 80% Volume
WITH merchant_volume AS (
    SELECT 
        m.merchant_id,
        m.merchant_name,
        m.category,
        ROUND(SUM(t.amount), 0) AS total_volume
    FROM transactions t
    JOIN merchants m ON t.merchant_id = m.merchant_id
    WHERE t.status = 'Success'
    GROUP BY m.merchant_id, m.merchant_name, m.category
),
ranked AS (
    SELECT *,
        SUM(total_volume) OVER (ORDER BY total_volume DESC) AS cumulative_volume,
        SUM(total_volume) OVER () AS grand_total
    FROM merchant_volume
)
SELECT 
    merchant_id,
    merchant_name,
    category,
    total_volume,
    ROUND(cumulative_volume * 100.0 / grand_total, 2) AS cumulative_pct
FROM ranked
WHERE cumulative_volume <= grand_total * 0.80
ORDER BY total_volume DESC;

-- Q25: Customer Lifetime Value (CLV) by City
WITH user_clv AS (
    SELECT 
        t.user_id,
        u.city,
        u.occupation,
        COUNT(t.transaction_id) AS total_transactions,
        ROUND(SUM(t.amount), 0) AS lifetime_value,
        DATEDIFF(MAX(t.transaction_date), MIN(t.transaction_date)) AS active_days
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.status = 'Success'
    GROUP BY t.user_id, u.city, u.occupation
)
SELECT 
    city,
    COUNT(user_id) AS total_users,
    ROUND(AVG(lifetime_value), 0) AS avg_clv,
    ROUND(MAX(lifetime_value), 0) AS max_clv,
    ROUND(AVG(total_transactions), 1) AS avg_transactions_per_user,
    ROUND(AVG(active_days), 0) AS avg_active_days
FROM user_clv
GROUP BY city
ORDER BY avg_clv DESC
LIMIT 15;
