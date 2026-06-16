# LinkedIn Post — caption options

## ▶️ Main caption (copy–paste this)

📊 I just wrapped up a SQL analytics project on a PayPal transactions dataset — 16 real-world business questions, end to end.

The premise: act as the data analyst for PayPal's finance, sales, and marketing teams and answer the questions they'd actually ask — using nothing but SQL.

A few of the problems I solved 👇
🔹 Top 5 markets by funds sent & received in Q4 2023
🔹 Currency-risk exposure — which currencies carry the most volume
🔹 Merchant performance scoring (Excellent → Below Average)
🔹 International vs domestic transaction classification for compliance
🔹 "Consistently engaged" users — active in ≥6 of the last 12 months
🔹 Monthly merchant reports flagging months above $50,000

Concepts I got hands-on with:
✅ JOINs & self-joins (joining the users table twice to compare sender vs recipient countries)
✅ Multi-condition CASE logic for tiered categorization
✅ Aggregations with GROUP BY / HAVING
✅ Window-style monthly activity counts with DATE_FORMAT

💡 Biggest lesson: date filtering is sneakier than it looks. For a range like "22 May 2023 → 22 May 2024," using MONTH()/YEAR() functions silently drops rows at the boundaries. Switching to a clean half-open range (`>= start AND < end`) fixed it and runs faster because it can use an index. Small detail, big difference.

All 16 questions + queries are on my GitHub 👉 https://github.com/aditya-kumaarr/paypal-sql-analysis

Always open to feedback on cleaner approaches — drop a comment if you'd write any of these differently!

#SQL #DataAnalytics #MySQL #DataAnalysis #Database #FinTech #LearningInPublic #DataScience


---

## ▶️ Shorter alternative (if you prefer concise)

Just finished a SQL case study on a PayPal transactions dataset — 16 business questions answered for finance, sales & marketing teams. 📊

Covered: market analysis, currency-risk exposure, merchant scoring, user segmentation, and compliance reporting — using JOINs, self-joins, CASE logic, and aggregations in MySQL.

Biggest takeaway: clean date-range filtering (`>= start AND < end`) beats MONTH()/YEAR() functions — fewer bugs, better performance.

Full breakdown + queries on GitHub 👉 https://github.com/aditya-kumaarr/paypal-sql-analysis

#SQL #DataAnalytics #MySQL #FinTech #LearningInPublic


---

## 📌 Posting tips
- Replace **https://github.com/aditya-kumaarr/paypal-sql-analysis** with your GitHub repo URL.
- Attach **paypal_sql_project.pdf** to the post (LinkedIn renders it as a swipeable document — great reach).
- Best time to post: Tue–Thu, 9–11 AM your timezone.
- Reply to early comments quickly — it boosts the post in the feed.
- Consider adding 1 screenshot of a query + its output as the post image for extra stopping power.
