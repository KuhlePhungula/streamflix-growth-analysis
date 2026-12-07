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



-- ==================================================
-- SECTION C: Window Functions - ranking
-- ==================================================

-- Q9: Rank all shows by number of plays
SELECT s.title, COUNT(v.view_id) AS total_plays, RANK() OVER (
  ORDER BY COUNT(v.view_id) DESC
) AS show_rank
FROM show show
LEFT JOIN views v ON s.show_id = v.show_id
GROUP BY s.show_id, s.title
ORDER BY show_rank;


-- Q10: MOst-watched show in each genre
WITH show_plays AS (
  SELECT s.show_id, s.title, s.genre, COUNT(v.view_id) AS total_plays
  FROM shows s 
  LEFT JOIN views v ON s.show_id = v.show_id
  GROUP BY s.show_id, s.title, s.genre
),

ranked_shows AS (
  SELECT title, genre, total_plays, RoW_NUMBER() OVER (
    PARTITION BY genre
    ORDER BY total_plays DESC
  ) AS genre_rank
  FROM show_plays
)

SELECT title, enre, total_plays
FROM ranked_shows
WHERE enre_rank = 1;


-- Q11: Ranking users within their plan by total watch time
WITH watch_time AS (
  SELECT u.user_id, u.full_name, u.plan, SUM(v.minutes_watched) AS total_minutes
  FROm users u 
  JOIN views v ON u.user_id = v.user_id
  GROUP BY u.user_id, u.full_name, u.plan
)

SELECT plan, full_name, total_minutes, RANK() OVER (
  PARTITION BY plan
  ORDER BY total_minutes DESC
) AS user_rank
FROM watch_time
ORDER BY plan, user_rank;


-- Q12: Each show's plays as a percentage of all plays
WITH show_plays AS (
  SELECT = s.show_id, s.title, COUNT(v.view_id) AS total_plays
  FROM shows s 
  LEFT JOIN views v ON s.show_id = v.show_id
  GROUP BY s.show_id, s.title
)

SELECT title, total_plays, ROUND(100.0 * total_plays / SUM(total_plays) OVER (), 2) AS play_percentage
FROM show_plays
ORDER BY total_plays DESc;


-- Q13: Using NTILE(4) to split users into four engagement quartiles
WITH watch_time AS (
  SELECT u.user_id, u.full_name,
COALESCE(SUM(v.minutes_watched), 0) AS total_minutes
  FROM users u 
  LEFT JOIN views v ON u.user_id = v.user_id
  GROUP BY u.user_id, u.full_name
)

SELECT full_name, total_minutes, NTILE(4) OVER (
  ORDER BY total_minutes DESC
) AS engagement_quartiles
FROM watch_time
ORDER BY engagement_quartiles, total_minutes DESC;



-- ==================================================
-- SECTION D: Window Functions - trends over time
-- ==================================================

WITH monthly_revenue AS (
  SELECT strftime('%Y-%m', pay_date) AS month,
  SUM(amount) AS revenue
  FROM payments
  GROUP BY month 
)

SELECT month, revenue, SUM(revenue) OVER (
  ORDER BY month
  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW 
) AS cumulative_revenue
FROM monthly_revenue
ORDER BY month ASC;


-- Q15: Monthly signups and month-over-month change using LAG()
WITH monthly_signups AS (
  SELECT strftime('%Y-%m', signup_date) AS month,
  COUNT(*) AS signups
  FROM users
  GROUP BY month
),

signup_trends AS (
  SELECT month, signups, LAG(signups) OVER (
    ORDER BY month
  ) AS previous_month_signups
  FROM monthly_signups
)

SELECT month, signups, previous_month_signups, signups - previous_month_signups AS signup_change
FROM signup_trends
ORDER BY month;


-- Q16: Monthly revenue and percentage change using LAG()
WITH monthly_revenue AS (
  SELECT strftime('%Y-%m', pay_date) AS month,
  SUM(amount) AS revenue
  FROM payments
  GROUP BY month
),

revenue_trends AS (
  SELECT month, revenue, LAG(revenue) OVER (
    ORDER BY month
  ) AS previous_month_revenue
  FROM monthly_revenue
)

SELECT month, revenue, previous_month_revenue, ROUND(100.0 * (revenue - previous_month_revenue) / NULLIF(previous_month_revenue, 0)
, 2) AS percentage_change
FROM revenue_trends
ORDER BY month;


-- Q17: User 1's viewing history and days since their previous view 
WITH user_views AS (
  SELECT view_id, user_id, show_id, watch_date, LAG(watch_date) OVER (
    ORDER BY watch_date, view_id
  ) AS previous_view_date
  FROM views
  WHERE user_id = 1
)

SELECT view_id, user_id, watch_date, previous_view_date, ROUND(
  julianday(watch_date) - julianday(previous_view_date)) AS days_since_previous_view
FROM user_views
ORDER BY watch_date, view_id;



-- ==================================================
-- SECTION E: Cohort and Retention
-- ==================================================

-- Q18: users by signup month cohort
SELECT strftime('%Y-%m', signup_date) AS cohort_month, COUNT(*) AS total_users, SUM(
  CASE WHEN is_active = 1 THEN 1 ELSE 0 END) AS active_users,
  ROUND(100.0 * SUM(CASE WHEN is_active = 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS retention_percentage
  FROM users
  GROUP BY cohort_month
  ORDER BY cohort_month;


-- Q19: Best and Worst retention cohorts
WITH cohort_retention AS (
  SELECT strftime('%Y-%m', signup_date) AS cohort_month,
  COUNT(*) AS total_users,
  SUM(CASE WHEN is_active = 1 THEN 1 ELSE 0 END) AS active_users,
  ROUND(100.0 * SUM(CASE WHEN is_active = 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS retention_percentage
  FROM users
  GROUP BY cohort_month
)

SELECt * cohort_retention
ORDER BY cohort_retention DESC;


-- Q20: Active users with no viewing for 30+ days (at risk of cancelling)
WITH last_view AS (
  SELECT user_id, MAX(watch_date) AS last_view_date
  FROM views
  GROUP BY user_id
),
days_gap AS (
  SELECT u.user_id, u.full_name, LOWER(u.country) AS country, u.plan,
    l.last_view_date,
    ROUND(julianday((SELECT MAX(watch_date) FROM views))
    - julianday(l.last_view_date)) AS days_inactive
  FROM users u
  LEFT JOIN last_view l ON u.user_id = l.user_id
  WHERE u.is_active = 1
)
SELECT *
FROM days_gap
WHERE days_inactive > 30 OR days_inactive IS NULL
ORDER BY days_inactive DESC;