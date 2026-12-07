# Process Journal

**Project:** StreamFlix Growth Analysis (SQL Project 2)
**Name:** Kuhlekonke Phungula
**Tool:** SQLite on sqliteonline.com

---

## 1. Setting up and checking the database

I ran the whole of `streamflix_v2_setup.sql` in sqliteonline.com and then checked the row counts against the brief: 20 users, 14 shows, 120 views and 69 payments. I also looked at the messy data the brief warned about: some `NULL` ages, one `NULL` show rating, and a country column with three spellings of South Africa (`South Africa`, `south africa`, `SOUTH AFRICA`). I also ran `SELECT name FROM sqlite_master WHERE type = 'table'` once to confirm which tables were in the session.

I worked through the questions section by section, A to E, and checked each result against the checkpoints in the brief: January signups = 3 and February = 4 (Q1), January revenue = R447 (Q2), 9 users above average watch time (Q5), Ocean Deep first with 13 plays (Q9), Palesa Moloi first in Premium with 400 minutes (Q11), a running total ending at R10,681 (Q14), and January retention of 66.7% (Q18).

---

## 2. How each query works

### Section A: Dates and time

**Q1, signups per month.** `strftime('%Y-%m', signup_date)` cuts each date down to year and month, and `GROUP BY month` with `COUNT(*)` counts the users in each one. Result: 3, 4, 4, 4, 4, 1 from January to June.

**Q2, revenue per month.** The same pattern on the `payments` table, with `SUM(amount)` instead of a count. Result: R447 in January rising to R2,683 in June.

**Q3, how long cancelled users stayed.** `julianday(cancel_date) - julianday(signup_date)` turns two dates into day numbers so they can be subtracted. `WHERE is_active = 0` keeps only cancelled users and `ORDER BY ... DESC` puts the longest stay first. Five users have cancelled, the longest after 85 days (Sipho Dlamini) and the shortest after 25 (Tshepo Maseko).

**Q4, average age per plan.** `AVG(age)` with `GROUP BY plan`. `AVG` ignores `NULL` ages automatically, so the average is of users whose age is known. Premium 36.2, Standard 34.3, Basic 25.5.

### Section B: CTEs

**Q5, users above the average watch time.** A CTE called `watch_time` adds up minutes per user. The main query then keeps users whose total is above `(SELECT AVG(total_minutes) FROM watch_time)`. 9 users qualify, led by user 16 with 400 minutes.

**Q6, revenue and share per plan.** `payments` has no plan column, so the CTE joins it to `users` on `user_id` and sums per plan. In the main query, `SUM(total_revenue) OVER ()` is the grand total (an empty `OVER ()` means "the whole table"), so `100.0 * total_revenue / SUM(...) OVER ()` gives each plan's percentage. Premium 50.3%, Standard 32.09%, Basic 17.61%.

**Q7, shows played more than average.** The CTE counts plays per show using a `LEFT JOIN` from `shows` to `views`, so a show with no plays would still appear with 0. The main query keeps shows above the average of that CTE. Seven shows qualify, led by Ocean Deep (13).

**Q8, most engaged user per country.** There are two CTEs. The first one totals minutes per user, using `LOWER(u.country) AS country` so that the three spellings of South Africa become one, and `LEFT JOIN` plus `COALESCE(..., 0)` so users who never watched get 0 instead of `NULL`. The second one uses `ROW_NUMBER() OVER (PARTITION BY country ORDER BY total_minutes DESC)` to number users from the top inside each country. The final query keeps `user_rank = 1`. Result: Palesa Moloi (South Africa, 400), David Mwangi (Kenya, 367), Fatima Bello (Nigeria, 362).

### Section C: Window functions (ranking)

**Q9, rank shows by plays.** `COUNT(v.view_id)` gives plays per show and `RANK() OVER (ORDER BY COUNT(v.view_id) DESC)` ranks them. The window function runs after the `GROUP BY`, which is why it can use the count. `RANK()` gives ties the same rank and then skips, so Code Red and Cyber Hunt (10 plays each) are both rank 4 and the next show is rank 6.

**Q10, most-watched show per genre.** The first CTE counts plays per show. The second uses `ROW_NUMBER() OVER (PARTITION BY genre ORDER BY total_plays DESC)`, and the final query keeps row 1 in each genre. I filter in the outer query because a window function cannot be used directly in `WHERE`. Result: Jozi Beats (Comedy), Ocean Deep (Documentary), The Last Goal (Drama), Code Red (Thriller).

**Q11, users ranked within their plan.** A CTE totals minutes per user with their plan. `RANK() OVER (PARTITION BY plan ORDER BY total_minutes DESC)` then ranks users inside each plan. It uses a normal `JOIN`, so users with no views do not appear. Palesa Moloi is rank 1 in Premium with 400, matching the checkpoint.

**Q12, each show's share of all plays.** Plays per show in a CTE, then `100.0 * total_plays / SUM(total_plays) OVER ()`. The shares add up to 100%. Ocean Deep is 10.83%.

**Q13, engagement quartiles.** `NTILE(4) OVER (ORDER BY total_minutes DESC)` splits the 20 users into four groups of 5, with quartile 1 the most engaged. `LEFT JOIN` and `COALESCE` keep the three users with 0 minutes in the bottom group.

### Section D: Trends over time

**Q14, running revenue total.** A CTE gives revenue per month, and `SUM(revenue) OVER (ORDER BY month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)` adds each month to everything before it. It ends at R10,681, matching the checkpoint.

**Q15, signup change per month.** `LAG(signups) OVER (ORDER BY month)` brings in the previous month's signups on the same row, and subtracting gives the change. The first month is `NULL` because there is no previous month. The June change is -3.

**Q16, revenue percentage change.** The same idea with revenue: `100.0 * (revenue - previous_month_revenue) / NULLIF(previous_month_revenue, 0)`. `NULLIF` turns a zero into `NULL`, so there is never a divide-by-zero error. The growth falls from 144.52% in February to 1.9% in June.

**Q17, days between user 1's views.** `LAG(watch_date)` is applied to user 1's views only (filtered in the CTE), ordered by `watch_date, view_id` so two views on the same day have a fixed order. Then `julianday(watch_date) - julianday(previous_view_date)` gives the gap in days. User 1 has 8 views and the gaps are 5, 50, 15, 58, 14, 8 and 22 days.

### Section E: Cohorts and retention

**Q18, retention per signup month.** Users are grouped by signup month (their cohort). `SUM(CASE WHEN is_active = 1 THEN 1 ELSE 0 END)` counts the active ones, and `100.0 * active / COUNT(*)` is the retention percentage. January is 66.7% (2 of 3), February to May are 75.0% and June is 100%.

**Q19, best and worst cohorts.** The same calculation in a CTE and then sorted by retention percentage, so the best cohort is at the top and the worst at the bottom. June is highest (but it is only 1 user) and January lowest.

**Q20, my own question: which active users are at risk of cancelling?** The first CTE finds each user's most recent view with `MAX(watch_date)`. The second works out the days since that view, measured from the latest date in the data rather than from today's date, so the result is repeatable. It only includes active users (`is_active = 1`), and uses a `LEFT JOIN` so active users who never watched anything would also be caught (`days_inactive IS NULL`). Only one user is more than 30 days inactive: Amara Eze, at 38 days. The business question is "who should the retention team contact before they leave?"

---

## 3. What was hardest

Combining a CTE with a window function was the hardest part. In Q8 I needed to do three things in order: clean the country, total the minutes per user, then rank inside each country. Window functions also cannot be filtered directly in `WHERE`, so the ranking has to sit in a CTE and be filtered in the query after it. Once I thought of it as "build the table first, then filter it", it clicked. The one-line idea that helped was that a window function calculates across rows without collapsing them the way `GROUP BY` does.

---

## 4. Problems I hit and how I solved them

- **Q3 returned nothing.** I had written `WHERE is_active = 'cancelled'`, but `is_active` stores numbers (1 and 0), not words, so no row matched. I also had a typo in the table name (`usres`) and had sorted ascending instead of longest first. I changed it to `is_active = 0`, fixed the spelling and used `DESC`.
- **Q6 gave an error.** The join said `p.user_id = user_id`, and because both `payments` and `users` have a `user_id` column, SQLite did not know which was meant (an "ambiguous column" error). Writing `u.user_id` fixed it.
- **"No such table: payments".** The tables were not in my session, so I re-ran the whole setup file and re-checked the counts before running the query again.
- **Q8 gave "no such column: country".** In the first CTE I had written `LOWER(u.country)` without an alias, so the column was not called `country` in the next step. Adding `AS country` fixed it, and I could then use plain `country` in the later steps.
- **Messy country values.** I realised that grouping by raw country would treat `South Africa` and `south africa` as different countries and produce several "winners" for South Africa, so I used `LOWER()` inside the query instead of editing the data.
- **Q20 needed rethinking.** My first version filtered on `julianday(last_view_date) > 30`, which compares a date number to 30 and is always true. It also measured from `'now'` (today's date) rather than the end of the data, and included users who had already cancelled. I rewrote it to measure the gap from the latest date in the data, test the gap itself, and look at active users only.
- **Typos before submitting.** Several of my queries had spelling mistakes in table names, column names and keywords (for example `show show`, `enre`, a stray `=` after `SELECT`, and a missing `FROM` in Q19), so I fixed those and re-ran each query to confirm it works.

---

## 5. How I used AI

I used AI to help me learn and check my work:

- It explained dates, CTEs and window functions (`PARTITION BY`, `RANK` vs `ROW_NUMBER`, `NTILE`, `LAG`) using examples on different data, so I did not have to read all the course material.
- I pasted queries that errored (Q3, Q6, Q8 and Q20) and asked what was wrong. It explained the cause of each error and I made the fixes myself.

---

## 6. What I found

The full analysis is in [FINDINGS.md](FINDINGS.md). In short:

- Revenue grew from R447 in January to R2,683 in June, but June grew by only 1.9% because signups dropped from 4 a month to 1.
- Premium brings in 50.3% of revenue and has had no cancellations.
- Cancellations come almost entirely from Basic, and the three users who never watched anything are all Basic subscribers who cancelled.
- Recommendation: help new Basic subscribers start watching in their first two weeks, and restart acquisition with a focus on Premium.
