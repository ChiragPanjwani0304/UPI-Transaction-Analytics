# 💳 UPI Transaction Analytics

![Python](https://img.shields.io/badge/Python-3.11-blue?style=for-the-badge&logo=python)
![MySQL](https://img.shields.io/badge/MySQL-8.0-orange?style=for-the-badge&logo=mysql)
![PowerBI](https://img.shields.io/badge/PowerBI-Dashboard-yellow?style=for-the-badge&logo=powerbi)
![Flask](https://img.shields.io/badge/Flask-WebApp-black?style=for-the-badge&logo=flask)
![ML](https://img.shields.io/badge/ML-RandomForest-green?style=for-the-badge&logo=scikitlearn)

> An end-to-end data analytics project simulating a UPI/Digital Payments platform — combining MySQL, Python, Machine Learning, and Power BI to deliver actionable business intelligence and a live churn prediction web app.

---

## 📌 Business Problem Statement

India's digital payments ecosystem processes billions of UPI transactions annually. Payment platforms like PhonePe, GPay, and Paytm face five core challenges this project addresses:

- **Transaction Failures:** Understanding why transactions fail and which channels are most unreliable
- **City-level Performance Gaps:** Identifying underperforming cities with high failure rates
- **Customer Churn:** Predicting which users are likely to stop transacting before it happens
- **Merchant Performance:** Identifying top-performing merchant categories and cities
- **Revenue Concentration:** Understanding which user segments and transaction types drive the most volume

---

## 🎯 Core Objective

Transition from **reactive** (reacting after users churn) to **proactive** (predicting and preventing churn) by building a full analytics pipeline — from raw data to interactive dashboard to live ML predictions.

---

## 🏗️ Project Architecture


---

## 🛠️ Tools & Technologies

| Tool | Purpose |
|------|---------|
| Python 3.11 | Data generation, EDA, ML modeling |
| MySQL 8.0 | Database design, storage, SQL analysis |
| Power BI Desktop | Interactive 5-page dashboard |
| Flask | Churn prediction web application |
| Scikit-learn | Random Forest classifier |
| Pandas / NumPy | Data manipulation |
| Jupyter Notebook | EDA and ML development |
| Git & GitHub | Version control |

---

## 📁 Project Structure


---

## 📊 Dataset

Synthetically generated using clinically realistic statistical distributions modeled on real UPI transaction patterns:

| Table | Rows | Description |
|-------|------|-------------|
| users | 10,000 | Customer demographics, bank, occupation, income |
| merchants | 500 | Merchant details, category, city, rating |
| transactions | 200,000 | 2 years of payment data (Jan 2023 – Dec 2024) |

**Key Dataset Stats:**
- 💰 Total Volume: ₹18,465 Crore
- ✅ Success Rate: 85%
- 📱 UPI Share: 54.88% of all transactions
- 🏙️ Cities covered: 50 major Indian cities

---

## 🗄️ MySQL Schema

3-table relational schema with primary and foreign keys:

```sql
users (user_id PK, name, age, gender, city, occupation, bank, 
       registration_date, monthly_income)

merchants (merchant_id PK, merchant_name, category, city, bank, rating)

transactions (transaction_id PK, user_id FK, merchant_id FK,
              transaction_type, upi_app, amount, transaction_date,
              status, failure_reason)
```

---

## 📈 SQL Analysis — 25 Business Queries

### 🔹 Core Business Metrics (Q1–Q10)

**Q1: Total Transaction Volume & Value**
```sql
SELECT 
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 0) AS total_volume_inr,
    ROUND(AVG(amount), 0) AS avg_transaction_value
FROM transactions;
```
> **Insight:** Platform processed 200,000 transactions worth ₹18,465 Crore over 2 years.

---

**Q2: Success vs Failed vs Pending Breakdown**
```sql
SELECT 
    status,
    COUNT(*) AS count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM transactions), 2) AS percentage
FROM transactions
GROUP BY status
ORDER BY count DESC;
```
> **Insight:** 85% success rate — platform is reliable but 10% failure rate needs attention.

---

**Q3: Revenue by Transaction Type**
```sql
SELECT 
    transaction_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 0) AS total_volume,
    ROUND(AVG(amount), 0) AS avg_amount
FROM transactions
GROUP BY transaction_type
ORDER BY total_volume DESC;
```
> **Insight:** RTGS carries highest avg value (₹10.8L) while UPI drives highest volume (110K transactions).

---

**Q4: Top 10 Cities by Transaction Volume**
```sql
SELECT 
    u.city,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 0) AS total_volume
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.city
ORDER BY total_volume DESC
LIMIT 10;
```
> **Insight:** Meerut, Tiruchirappalli and Bareilly lead in transaction volume — surprising Tier-2 city dominance.

---

**Q5: UPI App Market Share**
```sql
SELECT 
    upi_app,
    COUNT(*) AS transactions,
    ROUND(COUNT(*) * 100.0 / 
    (SELECT COUNT(*) FROM transactions WHERE upi_app IS NOT NULL), 2) AS market_share_pct
FROM transactions
WHERE upi_app IS NOT NULL
GROUP BY upi_app
ORDER BY transactions DESC;
```
> **Insight:** All 6 UPI apps hold roughly equal market share (~16-17%) — highly competitive market.

---

**Q6: Top 10 Merchants by Transaction Volume**
```sql
SELECT 
    m.merchant_name, m.category, m.city,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 0) AS total_volume
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
GROUP BY m.merchant_id, m.merchant_name, m.category, m.city
ORDER BY total_volume DESC
LIMIT 10;
```
> **Insight:** Top merchants span Healthcare and Travel categories — high ticket size categories dominate.

---

**Q7: Transaction Volume by Merchant Category**
```sql
SELECT 
    m.category,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 0) AS total_volume,
    ROUND(AVG(t.amount), 0) AS avg_transaction
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
GROUP BY m.category
ORDER BY total_volume DESC;
```
> **Insight:** Healthcare and Travel lead in volume — high-value essential spending dominates UPI.

---

**Q8: Monthly Transaction Trend**
```sql
SELECT 
    DATE_FORMAT(transaction_date, '%Y-%m') AS month,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 0) AS total_volume
FROM transactions
GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
ORDER BY month;
```
> **Insight:** February consistently dips due to fewer calendar days — pattern seen across both years.

---

**Q9: Revenue by User Occupation**
```sql
SELECT 
    u.occupation,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 0) AS total_volume
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.occupation
ORDER BY total_volume DESC;
```
> **Insight:** Salaried users drive highest volume — stable income = consistent digital payments behavior.

---

**Q10: Gender-wise Transaction Behaviour**
```sql
SELECT 
    u.gender,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(t.amount), 0) AS total_volume,
    ROUND(COUNT(t.transaction_id) * 100.0 / 
    (SELECT COUNT(*) FROM transactions), 2) AS pct_of_total
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.gender
ORDER BY total_volume DESC;
```
> **Insight:** Male users contribute 60% of transactions — opportunity to drive female user engagement.

---

### 🔹 Advanced Business Intelligence (Q11–Q20)

**Q11: Failure Rate by Transaction Type**
```sql
SELECT 
    transaction_type,
    COUNT(*) AS total,
    ROUND(SUM(CASE WHEN status = 'Failed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS failure_rate_pct
FROM transactions
GROUP BY transaction_type
ORDER BY failure_rate_pct DESC;
```
> **Insight:** Identifies which payment channels are least reliable for targeted infrastructure investment.

---

**Q12: Most Common Failure Reasons**
```sql
SELECT 
    failure_reason,
    COUNT(*) AS occurrences,
    ROUND(COUNT(*) * 100.0 / 
    (SELECT COUNT(*) FROM transactions WHERE status = 'Failed'), 2) AS pct_of_failures
FROM transactions
WHERE status = 'Failed'
GROUP BY failure_reason
ORDER BY occurrences DESC;
```
> **Insight:** Wrong PIN and Insufficient Funds are top failure reasons — user education can reduce failures.

---

**Q13: Peak Transaction Hours**
```sql
SELECT 
    HOUR(transaction_date) AS hour_of_day,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 0) AS total_volume
FROM transactions
GROUP BY HOUR(transaction_date)
ORDER BY total_transactions DESC;
```
> **Insight:** Identifies peak load hours for infrastructure scaling decisions.

---

**Q14: City-wise Failure Rate**
```sql
SELECT 
    u.city,
    COUNT(t.transaction_id) AS total_transactions,
    ROUND(SUM(CASE WHEN t.status = 'Failed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS failure_rate_pct
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.city
ORDER BY failure_rate_pct DESC
LIMIT 20;
```
> **Insight:** Smaller cities show higher failure rates — network infrastructure investment needed.

---

**Q15: Cities with Most Bank Server Failures**
```sql
SELECT 
    u.city, COUNT(*) AS bank_server_failures
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.failure_reason = 'Bank Server Down'
GROUP BY u.city
ORDER BY bank_server_failures DESC
LIMIT 15;
```
> **Insight:** Tier-2/3 cities face disproportionate bank server failures — rural banking infrastructure gap.

---

**Q16: Monthly Active Users (MAU)**
```sql
SELECT 
    DATE_FORMAT(transaction_date, '%Y-%m') AS month,
    COUNT(DISTINCT user_id) AS monthly_active_users
FROM transactions
WHERE status = 'Success'
GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
ORDER BY month;
```
> **Insight:** MAU trend reveals platform growth and seasonal engagement patterns.

---

**Q17: New Users Per Month**
```sql
SELECT 
    DATE_FORMAT(first_txn_date, '%Y-%m') AS month,
    COUNT(*) AS new_users
FROM (
    SELECT user_id, MIN(transaction_date) AS first_txn_date
    FROM transactions
    GROUP BY user_id
) AS first_transactions
GROUP BY DATE_FORMAT(first_txn_date, '%Y-%m')
ORDER BY month;
```
> **Insight:** Tracks user acquisition velocity month over month.

---

**Q18: User Segmentation by Activity**
```sql
SELECT 
    user_type, COUNT(*) AS total_users
FROM (
    SELECT user_id,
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
```
> **Insight:** Majority are occasional users — engagement programs needed to convert to regular users.

---

**Q19: Average Transactions Per User by City**
```sql
SELECT 
    u.city,
    ROUND(COUNT(t.transaction_id) / COUNT(DISTINCT t.user_id), 1) AS avg_txn_per_user
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.city
ORDER BY avg_txn_per_user DESC
LIMIT 15;
```
> **Insight:** Cities with high avg transactions per user are most engaged — replicate their success factors.

---

**Q20: Peak Transaction Hours by Type**
```sql
SELECT 
    transaction_type,
    HOUR(transaction_date) AS hour_of_day,
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY transaction_type, HOUR(transaction_date)
ORDER BY transaction_type, total_transactions DESC;
```
> **Insight:** Different transaction types peak at different hours — RTGS during business hours, UPI in evenings.

---

### 🔹 Strategic & Executive Insights (Q21–Q25)

**Q21: Running Total — Cumulative Growth**
```sql
SELECT 
    month, monthly_volume,
    ROUND(SUM(monthly_volume) OVER (ORDER BY month), 0) AS cumulative_volume,
    ROUND((monthly_volume - LAG(monthly_volume) OVER (ORDER BY month)) * 100.0 / 
          LAG(monthly_volume) OVER (ORDER BY month), 2) AS mom_growth_pct
FROM (
    SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS month,
           ROUND(SUM(amount), 0) AS monthly_volume
    FROM transactions WHERE status = 'Success'
    GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
) AS monthly
ORDER BY month;
```
> **Insight:** Month-on-month growth tracking reveals revenue volatility and growth trajectory.

---

**Q22: RFM User Segmentation**
```sql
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
FROM transactions WHERE status = 'Success'
GROUP BY user_id;
```
> **Insight:** RFM segmentation enables targeted marketing — Champions get loyalty rewards, At Risk get win-back campaigns.

---

**Q23: RFM Segment Summary**
```sql
SELECT 
    rfm_segment,
    COUNT(*) AS total_users,
    ROUND(AVG(monetary), 0) AS avg_monetary,
    ROUND(AVG(frequency), 1) AS avg_frequency
FROM ( [RFM subquery from Q22] ) AS rfm
GROUP BY rfm_segment
ORDER BY total_users DESC;
```
> **Insight:** Champions generate 4x more monetary value than churned users — retention ROI is massive.

---

**Q24: Pareto Analysis — Top Merchants**
```sql
WITH merchant_volume AS (
    SELECT m.merchant_id, m.merchant_name, m.category,
           ROUND(SUM(t.amount), 0) AS total_volume
    FROM transactions t JOIN merchants m ON t.merchant_id = m.merchant_id
    WHERE t.status = 'Success'
    GROUP BY m.merchant_id, m.merchant_name, m.category
),
ranked AS (
    SELECT *, 
           SUM(total_volume) OVER (ORDER BY total_volume DESC) AS cumulative_volume,
           SUM(total_volume) OVER () AS grand_total
    FROM merchant_volume
)
SELECT merchant_name, category, total_volume,
       ROUND(cumulative_volume * 100.0 / grand_total, 2) AS cumulative_pct
FROM ranked WHERE cumulative_volume <= grand_total * 0.80
ORDER BY total_volume DESC;
```
> **Insight:** Top 20% merchants drive 80% of revenue — Pareto principle confirmed. Protect these relationships.

---

**Q25: Customer Lifetime Value by City**
```sql
WITH user_clv AS (
    SELECT t.user_id, u.city,
           ROUND(SUM(t.amount), 0) AS lifetime_value,
           COUNT(t.transaction_id) AS total_transactions
    FROM transactions t JOIN users u ON t.user_id = u.user_id
    WHERE t.status = 'Success'
    GROUP BY t.user_id, u.city
)
SELECT city,
       COUNT(user_id) AS total_users,
       ROUND(AVG(lifetime_value), 0) AS avg_clv,
       ROUND(MAX(lifetime_value), 0) AS max_clv
FROM user_clv
GROUP BY city
ORDER BY avg_clv DESC
LIMIT 15;
```
> **Insight:** CLV varies significantly by city — high CLV cities deserve premium service investment.

---

## 🤖 Machine Learning — Churn Prediction

### Problem Definition
Churn = user has not transacted in the last 90 days (from Dec 31, 2024)

### Features Used
| Feature | Description |
|---------|-------------|
| frequency | Total number of transactions |
| monetary | Total transaction value |
| avg_transaction_value | Average amount per transaction |
| failure_rate | % of failed transactions |
| upi_usage_pct | % of transactions via UPI |
| active_months | Number of months user was active |

### Model Performance
| Metric | Score |
|--------|-------|
| Algorithm | Random Forest Classifier |
| ROC AUC Score | 0.77 |
| Accuracy | 69% |
| Precision (Churn) | 0.39 |
| Recall (Churn) | 0.70 |

### Key Finding
Recency was excluded from features to prevent data leakage — the model predicts churn purely from behavioral patterns, making it production-realistic.

---

## 🌐 Flask Churn Predictor Web App

A live web application that takes user behavior inputs and returns:
- Churn probability (%)
- Risk level (🔴 High / 🟠 Medium / 🟢 Low)
- Personalized retention recommendations

### Risk Levels & Actions
| Risk Level | Threshold | Recommended Action |
|------------|-----------|-------------------|
| 🔴 High Risk | ≥ 70% | 10% cashback, zero fee for 30 days, customer success manager |
| 🟠 Medium Risk | 40-70% | Re-engagement email, 5% cashback offer |
| 🟢 Low Risk | < 40% | Loyalty rewards, referral bonus |

---

## 📊 Power BI Dashboard

5-page interactive dashboard connected live to MySQL:

### Page 1 — Overview
KPI cards, monthly trend, transaction type breakdown, top cities

### Page 2 — Transaction Analysis
Status by type, failure reasons, monthly volume by type, UPI app market share

### Page 3 — User Behaviour
RFM segments, occupation analysis, gender split, top cities by users

### Page 4 — Merchant Analysis
Top merchants, category performance, city leaderboard

### Page 5 — Churn Insights
RFM distribution, monetary by segment, churn ratio, failure rate by segment

---

## 🏁 Key Business Conclusions

- 📱 **UPI dominates** with 54.88% of all transactions — mobile-first strategy is essential
- 🏙️ **Tier-2 cities lead** in transaction volume — Meerut, Bareilly, Tiruchirappalli outperform metros
- ❌ **Wrong PIN** is the #1 failure reason — user education campaigns can reduce failure rate by 20%+
- 🔴 **21.89% users are churned** — targeted re-engagement can recover significant revenue
- 🏆 **Champions generate 4x** more value than churned users — retention ROI is massive
- 🏥 **Healthcare & Travel** are highest value merchant categories — premium partnerships opportunity

---

## 🚀 How to Run This Project

### 1. Clone the repo
```bash
git clone https://github.com/ChiragPanjwani0304/UPI-Transaction-Analytics
cd UPI-Transaction-Analytics
```

### 2. Install dependencies
```bash
pip install pandas numpy scikit-learn xgboost matplotlib seaborn mysql-connector-python flask jupyter
```

### 3. Set up MySQL
- Create database: `upi_analytics`
- Run `SQL/schema.sql`
- Run `Notebooks/01_data_generation.ipynb` to generate and load data

### 4. Run the ML model
```bash
jupyter notebook Notebooks/02_churn_model.ipynb
```

### 5. Launch Flask app
```bash
cd Flask_App
python app.py
```
Open `http://127.0.0.1:5000`

### 6. Open Power BI Dashboard
Open `Dashboard/UPI_Analytics_Dashboard.pbix` in Power BI Desktop

---

## 👨‍💻 Author

**Chirag Panjwani**
- GitHub: [@ChiragPanjwani0304](https://github.com/ChiragPanjwani0304)

---

⭐ If you found this project useful, feel free to star the repo!