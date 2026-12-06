-- ==================================================
-- SQL Project 2 - StreamFlix Analytics: analysis.sql
-- Platform: sqliteonline.com (SQLite)
-- Name: Kuhlekonke Phungula
-- ==================================================


-- ==================================================
-- SECTION A: Dates and time
-- ==================================================

-- Q1: Number of users signed up each month
SELECT strftime('%Y-%m', signup_date) AS month, COUNT(*) AS signups
FROM users
GROUP BY month
ORDER BY month ASC;

-- Q2: Total revenue collected each month from payments table
SELECT strftime('%Y-%m', pay_date) AS month, SUM(amount) AS total_revenue
FROM payments
GROUP BY month
ORDER BY month ASC;

-- Q3: Show cancelled users and the number of days they stayed
SELECT full_name, ROUND(julianday(cancel_date) - julianday(signup_date)) AS days_stayed
FROM users
WHERE is_active = 0
ORDER BY days_stayed DESC;

-- Q4: Average age of users on each plan
SELECT plan, ROUND(AVG(age), 1) AS average_age
FROM users 
GROUP BY plan
ORDER BY average_age DESC;