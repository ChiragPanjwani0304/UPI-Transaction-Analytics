-- Create and select database
CREATE DATABASE IF NOT EXISTS upi_analytics;
USE upi_analytics;

-- Users table
CREATE TABLE users (
    user_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(50),
    age INT,
    gender VARCHAR(10),
    city VARCHAR(50),
    occupation VARCHAR(50),
    bank VARCHAR(20),
    registration_date DATE,
    monthly_income INT
);

-- Merchants table
CREATE TABLE merchants (
    merchant_id VARCHAR(10) PRIMARY KEY,
    merchant_name VARCHAR(50),
    category VARCHAR(50),
    city VARCHAR(50),
    bank VARCHAR(20),
    rating DECIMAL(3,1)
);

-- Transactions table
CREATE TABLE transactions (
    transaction_id VARCHAR(15) PRIMARY KEY,
    user_id VARCHAR(10),
    merchant_id VARCHAR(10),
    transaction_type VARCHAR(10),
    upi_app VARCHAR(20),
    amount DECIMAL(15,2),
    transaction_date DATETIME,
    status VARCHAR(10),
    failure_reason VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id)
);

-- Verify
SHOW TABLES;

USE upi_analytics;
SELECT 'users' as table_name, COUNT(*) as row_count FROM users
UNION ALL
SELECT 'merchants', COUNT(*) FROM merchants
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions;