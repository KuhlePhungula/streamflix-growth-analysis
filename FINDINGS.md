# StreamFlix Growth Report

**Analyst:** Kuhlekonke Phungula
**Period covered:** January to June 2026
**Data:** 20 subscribers, 14 shows, 120 views, 69 payments
**Evidence:** Every number comes from a query in [`analysis.sql`](analysis.sql). Query numbers are shown in brackets, e.g. (Q14). Where a figure comes from a small supporting check on the same tables rather than one of the 20 numbered queries, it is marked "supporting check".

---

## Summary

- **Revenue is growing, but the growth has nearly stopped.** Monthly revenue climbed from R447 in January to R2,683 in June, but June grew by only 1.9% after a 23% rise in May (Q2, Q16). Signups fell from 4 a month to 1 in June (Q15).
- **Premium carries the business.** Premium brings in 50.3% of all revenue (R5,373 of R10,681) and has not lost a single subscriber (Q6, supporting check).
- **The leak is Basic, not a particular month.** Every user who never watched anything is a Basic subscriber who cancelled, and 4 of the 5 cancellations come from Basic (Q3, Q13, supporting check).

---

## Growth

**Is StreamFlix growing? Yes, but it is slowing down sharply.**

- Total revenue collected so far is **R10,681** (Q14). The running total builds up as R447, R1,540, R3,229, R5,365, R7,998 and R10,681.
- Monthly revenue rose from R447 in January to R2,683 in June (Q2). The month-on-month growth rate fell every single month (Q16): **+144.5%** in February, **+54.5%** in March, **+26.5%** in April, **+23.3%** in May and just **+1.9%** in June.
- Part of that slowdown is expected, because a bigger base makes the same rand increase look smaller as a percentage. But June is more than that: revenue rose by only R50 (R2,633 to R2,683).
- The reason is visible in signups (Q15). StreamFlix added 3 users in January and then exactly 4 in each of February to May. In June it added **1**, a change of **-3** against May. Without new subscribers, revenue can only grow if existing ones stay, and two users cancelled in June (supporting check on cancel dates).

**Bottom line:** growth was driven by a steady stream of about 4 new signups a month. When that stream dropped, revenue growth flattened almost immediately.

---

## Revenue

**Which plan drives the most money? Premium, by a wide margin.**

- **Premium:** R5,373, which is 50.3% of all revenue (Q6)
- **Standard:** R3,427, which is 32.1%
- **Basic:** R1,881, which is 17.6%

Premium is only 7 of the 20 subscribers (supporting check) but earns half the revenue. That is partly the higher price (R199 compared with R99 for Basic), and partly retention: all 7 Premium subscribers are still active (supporting check).

**Month-by-month trend (Q2):** R447, R1,093, R1,689, R2,136, R2,633, R2,683. The line rises every month, but the steps get smaller: +R646, +R596, +R447, +R497, then +R50. The trend is flattening, not falling.

**Average age by plan (Q4):** Premium users average 36.2 years, Standard 34.3 and Basic 25.5. Basic subscribers are noticeably younger, which may be linked to price sensitivity, though 20 users is too few to be sure.

---

## Engagement

**Most popular shows (Q9, Q12):**

- **Ocean Deep** (Documentary) is the most played show with **13 plays, 10.8% of all 120 plays**.
- **Jozi Beats** (Comedy) is second with 12 plays (10.0%), and **The Last Goal** (Drama) is third with 11 (9.2%).
- The top three together account for 36 of 120 plays, or **30%**.
- Q7 shows 7 of the 14 shows are played more than the average number of plays (Ocean Deep, Jozi Beats, The Last Goal, Code Red, Cyber Hunt, Savanna Kings and Mama's Kitchen), so interest is spread across the catalogue rather than concentrated in one hit.
- The weakest shows are **Market Day and Night Shift**, with only 5 plays each (4.2%).

**Most popular genres:** Q10 shows the most-watched title in each genre: Ocean Deep (Documentary), Jozi Beats (Comedy), The Last Goal (Drama) and Code Red (Thriller, 10 plays). Every genre has a clear leader. As a supporting check on minutes watched, Drama leads with 1,356 minutes, followed by Thriller (1,312), Documentary (955) and Comedy (736).

**Most engaged users:**

- The most engaged user in each country (Q8) are **Palesa Moloi** (South Africa, 400 minutes), **David Mwangi** (Kenya, 367) and **Fatima Bello** (Nigeria, 362).
- The top engagement quartile (Q13) contains 5 users who each watched 333 minutes or more: four Premium subscribers and one Standard subscriber.
- Inside the Premium plan (Q11), Palesa Moloi ranks first with 400 minutes, ahead of David Mwangi (367) and Naledi Khumalo (338).
- **At the bottom, the picture is stark:** the lowest quartile (Q13) is made up entirely of Basic subscribers. Three of them (Kagiso Molefe, Tshepo Maseko and Nomsa Khoza) watched **0 minutes**.

**What to protect:** the top-quartile Premium viewers. **What to promote:** Ocean Deep, Jozi Beats and The Last Goal, which are already the three most played.

---

## Retention

**Which cohorts stick around? Retention is fairly even, so the problem is not about when users joined.**

Retention by signup month (Q18, Q19):

- **January:** 66.7% (2 of 3 still active), the lowest
- **February, March, April and May:** 75.0% each (3 of 4)
- **June:** 100% (1 of 1)

Overall, 15 of 20 subscribers (75%) are still active.

**How to read this carefully:**

- The January cohort looks worst, but it is also the oldest. It has had the longest time to cancel, so it is not a fair comparison with June, whose single user has only just joined.
- The 100% for June comes from one person, so it should not be treated as "the best cohort".
- Cohorts of 1 to 4 users are too small to draw strong conclusions from the differences between months.

**A clearer pattern appears when we look at who cancelled instead of when they joined.** Five users have cancelled (Q3), after stays of 85, 72, 70, 32 and 25 days, an average of 56.8 days. Supporting check on plan: **4 of the 5 cancelled users are on Basic** (4 of 6 Basic subscribers have left, 67%), 1 is on Standard (1 of 7) and none are on Premium (0 of 7).

**What might explain it:** the three users who never watched anything (Q13, 0 minutes) are all Basic and all cancelled, after stays of 72, 25 and 32 days. People who pay but never watch have little reason to stay, and the data suggests StreamFlix loses them within about one to two and a half months.

**Early warning (Q20):** among users who are still active, only one has gone quiet for more than 30 days: **Amara Eze** (Nigeria, Standard), who last watched on 23 May, 38 days before the end of the data. She is the one subscriber who currently looks at risk.

---

## Recommendation

**1. Stop Basic subscribers leaving before they start watching.**
Send a recommendation message (pointing to Ocean Deep, Jozi Beats and The Last Goal) to every new Basic subscriber in their first two weeks, and send a reminder to anyone who still has not watched anything. *Evidence:* all 3 users with 0 minutes are Basic and have cancelled (Q13, Q3), and Basic has lost 4 of its 6 subscribers.

**2. Restart acquisition, starting with Premium.**
Signups fell from 4 a month to 1 in June (Q15), and revenue growth dropped to 1.9% (Q16). Premium earns 50.3% of revenue (Q6) and has no cancellations, so each new Premium subscriber is worth more and is more likely to stay. Campaigns and upgrade offers should aim at it first.

Also add a simple alert for subscribers with no viewing for 30 days (Q20), and contact Amara Eze now.

---

## Limitations

- **The sample is very small.** There are 20 users, and each cohort has 1 to 4 people. A single cancellation moves a cohort's retention by 25 percentage points or more, so the differences between months should not be over-read.
- **The data shows what happened, not why.** There are no cancellation reasons, so the link between not watching and cancelling is a strong pattern but not proof.
- **One month is not a trend.** June's low signups could be a blip, so the slowdown should be confirmed with July data before big decisions are made.
- **Messy data:** country appears in three spellings (`South Africa`, `south africa`, `SOUTH AFRICA`), so any country analysis has to standardise it first, as Q8 does with `LOWER()`. After cleaning, South Africa has 11 of the 20 users, Nigeria 5 and Kenya 4 (supporting check).
