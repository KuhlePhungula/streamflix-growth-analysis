# StreamFlix Growth Analysis

A SQL investigation of the first six months (January to June 2026) of **StreamFlix**, a fictional African streaming service. Acting as the data analyst, I used dates, CTEs, window functions and cohort analysis to answer questions a Head of Growth would ask: Is revenue still growing? Which plan earns the most? Who is watching what? Are we keeping the users we win?

**Name:** Kuhlekonke Phungula
**Cohort:** Melsoft Academy, Data Science January 2026 Cohort
**Project:** SQL Project 2 
**Tool:** SQLite (via sqliteonline.com)

---

## Files

- **`streamflix_v2_setup.sql`:** creates and fills the four tables
- **`analysis.sql`:** all 20 queries (Q1 to Q20), numbered and commented
- **`FINDINGS.md`:** the growth report for management
- **`PROCESS.md`:** my project journal: how each query works, problems I hit and how I solved them
- **`README.md`:** this file

---

## The dataset

- **`users` (20 rows):** subscribers, with country, age, plan, monthly price, signup date, active or cancelled, and cancel date
- **`shows` (14 rows):** the catalogue, with title, genre, release year, rating and duration
- **`views` (120 rows):** who watched what, with date, minutes watched and device
- **`payments` (69 rows):** one row for every month a user paid, which makes revenue over time possible

The data is deliberately messy: some `NULL` ages, one unrated show, and a country column with three spellings of South Africa. I handle the country problem inside the queries with `LOWER()`.

---

## How to run it

1. Open [sqliteonline.com](https://sqliteonline.com) and choose SQLite.
2. Paste in all of `streamflix_v2_setup.sql` and run it. Check it worked: `SELECT COUNT(*) FROM users;` should return 20 (and 14 shows, 120 views and 69 payments).
3. Run the queries in `analysis.sql` one at a time. Window functions need a modern SQLite, and sqliteonline supports them.

---

## Headline findings

1. **Revenue growth has almost stopped.** Monthly revenue rose from R447 in January to R2,683 in June, but June grew by only 1.9% (after 23.3% in May) because signups fell from 4 a month to 1.
2. **Premium carries the business.** It earns 50.3% of all revenue (R5,373 of R10,681) and has had no cancellations.
3. **Basic subscribers who never start watching are the ones leaving.** The three users with zero minutes watched are all Basic and all cancelled, and 4 of the 5 cancellations come from Basic.

**Recommendation:** help new Basic subscribers start watching in their first two weeks, and restart acquisition with a focus on Premium. The full reasoning, supporting numbers and limitations are in [FINDINGS.md](FINDINGS.md).

---

## Skills demonstrated

- **Dates and time:** `strftime()` for monthly grouping, `julianday()` for date arithmetic
- **CTEs:** multi-step queries with `WITH`
- **Window functions:** `RANK()`, `ROW_NUMBER()`, `NTILE()`, `PARTITION BY`, running totals with `SUM() OVER`, and `LAG()` for month-over-month change
- **Cohort and retention analysis:** grouping users by signup month and calculating retention
- **Data cleaning:** `NULL` handling with `COALESCE`, `NULLIF` for safe division, and `LOWER()` to fix inconsistent text
- **Analysis and communication:** turning query results into business conclusions and a recommendation