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



-- ==================================================
-- SECTION B: CTEs
-- ==================================================

-- Q5: Users whose total minutes watched exceed the overall average
WITH watch_time AS (
  SELECT user_id, SUM(minutes_watched) AS total_minutes
  FROM views
  GROUP BY user_id
  )
  
 SELECT user_id, total_minutes
 FROM watch_time
 WHERE total_minutes > (SELECT AVG(total_minutes) FROM watch_time)
 ORDER BY total_minutes DESC;
 
 -- Q6: Total revenue per plan and each plan's percentage of all revenue
 WITH plan_revenue AS (
   SELECT u.plan, SUM(p.amount) AS total_revenue
   FROM payments p 
   JOIN users u ON p.user_id = u.user_id
   GROUP BY u.plan
   )
   
 SELECT plan, total_revenue, ROUND(100.0 * total_revenue / SUM(total_revenue) OVER (), 2) AS revenue_percentage
 FROM plan_revenue
 ORDER BY total_revenue DESC; 
 
 -- Q7: Shows played more than the average number of plays
 WITH plays_per_show AS (
   SELECT s.show_id, s.title, COUNT(v.view_id) AS total_plays
   FROM shows s 
   LEFT JOIN views v ON s.show_id = v.show_id
   GROUP by s.show_id, s.title
   )
   
 SELECT title, total_plays
 FROM plays_per_show
 WHERE total_plays > (SELECT AVG(total_plays) FROM plays_per_show)
 ORDER BY total_plays DESC;
 
 -- Q8: The most engaged user in each country
 WITH user_watch_time AS (
   SELECT u.user_id, u.full_name, LOWER(u.country) AS country,
 COALESCE(SUM(v.minutes_watched), 0) AS total_minutes
   FROM users u 
   LEFT JOIN views v ON u.user_id = v.user_id
   GROUP BY u.user_id, u.full_name, LOWER(u.country)
   ),
   
 ranked_users AS (
   SELECT user_id, full_name, country, total_minutes, ROW_NUMBER() OVER (
     PARTITION BY country
     ORDER BY total_minutes DESC
     ) AS user_rank
   FROM user_watch_time
   )
   
 SELECT full_name, country, total_minutes
 FROM ranked_users
 WHERE user_rank = 1
 ORDER BY total_minutes DESC;