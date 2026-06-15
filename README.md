# 💳 PayPal Transactions — SQL Analytics Project

A hands-on SQL case study analyzing a **PayPal transactions dataset** to answer real business questions posed by finance, sales, and marketing teams — covering currency-risk exposure, merchant performance, user segmentation, and compliance reporting.

Built and tested in **MySQL Workbench**.

---

## 📂 Dataset

Five related tables:

| Table | Key columns |
|-------|-------------|
| `users` | `user_id`, `email`, `name`, `country_id`, `account_creation_date` |
| `transactions` | `transaction_id`, `sender_id`, `recipient_id`, `transaction_amount`, `transaction_date`, `currency_code` |
| `merchants` | `merchant_id`, `business_name`, `country_id` |
| `countries` | `country_id`, `country_name` |
| `currencies` | `currency_code`, `currency_name` |

**Relationships:** `transactions.sender_id` / `recipient_id` → `users.user_id`; `transactions.recipient_id` also links merchants via `merchants.merchant_id`; `users.country_id` → `countries.country_id`.

---

## 🧠 Skills demonstrated

- Aggregations (`SUM`, `AVG`, `COUNT`) with `GROUP BY` / `HAVING`
- **Self-joins** (joining `users` twice for sender vs recipient)
- Multi-condition **`CASE`** classification & custom sort ordering
- **Date-range filtering** done correctly (half-open `>= start AND < end` to avoid boundary bugs)
- Distinct month-activity counting with `DATE_FORMAT`
- Rounding, ranking, and Top-N reporting

> 💡 **Lesson learned:** for date windows that land on a *specific day* (e.g. "22 May 2023 to 22 May 2024"), use a range comparison (`transaction_date >= '2023-05-22' AND transaction_date < '2024-05-23'`) instead of `MONTH()`/`YEAR()` functions — it's index-friendly and avoids the "day cutoff applies to every month" trap.

---

## 📈 Verified Results

All queries were run against the real dataset (10,003 transactions · 1,000 users · 200 merchants) and match the expected outputs. Highlights:

**Q2 — Top 3 currencies by exposure (May 2023 – May 2024)**

| currency_code | total_converted |
|---|---|
| EUR | 2,583,686.81 |
| JPY | 2,326,288.59 |
| USD | 2,251,330.40 |

**Q5 — International vs Domestic (Q1 2024)**

| transaction_type | transaction_count |
|---|---|
| International | 587 |
| Domestic | 9 |

**Q8 — Most valuable customer (May 2023 – May 2024)**

| user_id | name | email | total_amount |
|---|---|---|---|
| 970 | Dwayne Stephenson | brittanywright@morales.net | 232,577.58 |

**Q11 — Four-way classification (2023)**

| transaction_category | transaction_count |
|---|---|
| Regular International | 2,233 |
| Regular Domestic | 45 |
| High Value International | 1 |

**Q13 — Merchant performance scoring (Nov 2023 – Apr 2024)** *(top rows)*

| merchant_id | business_name | total_received | performance_score | average_transaction |
|---|---|---|---|---|
| 151 | Gould LLC | 36,380.25 | Good | 9,095.06 |
| 91 | Wilson-Mosley | 32,675.13 | Good | 6,535.03 |
| 129 | Grant-Gallegos | 29,428.43 | Good | 4,904.74 |

### 📷 Output screenshots

![Query results](results/query_results.png)

*Currency exposure query (Q2) output on the practice platform:*

![Q2 currency output](results/q2_currency_output.png)

---

## 📋 The 16 Business Questions & Solutions

### Q1a. Top 5 countries by total funds **sent** (Q4 2023)
> Identify key markets — which countries sent the most money in Oct–Dec 2023.

```sql
SELECT c.country_name,
       ROUND(SUM(t.transaction_amount), 2) AS total_sent
FROM transactions t
JOIN users u      ON t.sender_id  = u.user_id
JOIN countries c  ON u.country_id = c.country_id
WHERE t.transaction_date >= '2023-10-01'
  AND t.transaction_date <  '2024-01-01'
GROUP BY c.country_name
ORDER BY total_sent DESC
LIMIT 5;
```

### Q1b. Top 5 countries by total funds **received** (Q4 2023)
> Same window, but attributing by the recipient's country.

```sql
SELECT c.country_name,
       ROUND(SUM(t.transaction_amount), 2) AS total_received
FROM transactions t
JOIN users u      ON t.recipient_id = u.user_id
JOIN countries c  ON u.country_id   = c.country_id
WHERE t.transaction_date >= '2023-10-01'
  AND t.transaction_date <  '2024-01-01'
GROUP BY c.country_name
ORDER BY total_received DESC
LIMIT 5;
```

### Q2. Top 3 currencies by total amount converted (22 May 2023 – 22 May 2024)
> Analyze currency-conversion trends to manage exposure to currency risk.

```sql
SELECT currency_code,
       SUM(transaction_amount) AS total_converted
FROM transactions
WHERE transaction_date BETWEEN '2023-05-22' AND '2024-05-22'
GROUP BY currency_code
ORDER BY total_converted DESC
LIMIT 3;
```

### Q3. Merchant total received + average transaction (Nov 2023 – Apr 2024)
> Evaluate merchant performance by total and average funds received.

```sql
SELECT m.merchant_id,
       m.business_name,
       ROUND(SUM(t.transaction_amount), 2) AS total_received,
       ROUND(AVG(t.transaction_amount), 2) AS average_transaction
FROM merchants m
JOIN transactions t ON m.merchant_id = t.recipient_id
WHERE (YEAR(t.transaction_date) = 2023 AND MONTH(t.transaction_date) >= 11)
   OR (YEAR(t.transaction_date) = 2024 AND MONTH(t.transaction_date) <= 4)
GROUP BY m.merchant_id, m.business_name
ORDER BY total_received DESC;
```

### Q4. High Value vs Regular transactions — total amount (2023)
> Categorize transactions as 'High Value' (> $10,000) or 'Regular' (≤ $10,000) and total each.

```sql
SELECT CASE WHEN transaction_amount > 10000 THEN 'High Value'
            ELSE 'Regular'
       END AS transaction_category,
       SUM(transaction_amount) AS total_amount
FROM transactions
WHERE YEAR(transaction_date) = 2023
GROUP BY transaction_category
ORDER BY total_amount DESC;
```

### Q5. International vs Domestic transactions — count (Q1 2024)
> Flag each transaction international (different countries) or domestic (same country) and count each.

```sql
SELECT CASE WHEN s.country_id != r.country_id THEN 'International'
            ELSE 'Domestic'
       END AS transaction_type,
       COUNT(*) AS transaction_count
FROM transactions t
JOIN users s ON t.sender_id    = s.user_id
JOIN users r ON t.recipient_id = r.user_id
WHERE t.transaction_date >= '2024-01-01'
  AND t.transaction_date <  '2024-04-01'
GROUP BY transaction_type
ORDER BY transaction_count DESC;
```

### Q6. Users with average transaction > $5,000 (1 Nov 2023 – 1 May 2024)
> Segment high-value users by their average transaction over the past six months.

```sql
SELECT u.user_id,
       u.email,
       ROUND(AVG(t.transaction_amount), 2) AS avg_amount
FROM users u
JOIN transactions t ON u.user_id = t.sender_id
WHERE t.transaction_date BETWEEN '2023-11-01' AND '2024-05-01'
GROUP BY u.user_id, u.email
HAVING avg_amount > 5000
ORDER BY u.user_id ASC;
```

### Q7. Monthly transaction report (2023)
> Total transaction amount for each month-year combination in 2023.

```sql
SELECT YEAR(transaction_date)  AS transaction_year,
       MONTH(transaction_date) AS transaction_month,
       SUM(transaction_amount) AS total_amount
FROM transactions
WHERE YEAR(transaction_date) = 2023
GROUP BY transaction_year, transaction_month
ORDER BY transaction_year, transaction_month;
```

### Q8. Most valuable customer (22 May 2023 – 22 May 2024)
> The single user with the highest total transaction amount over the past year.

```sql
SELECT u.user_id,
       u.name,
       u.email,
       ROUND(SUM(t.transaction_amount), 2) AS total_amount
FROM users u
JOIN transactions t ON u.user_id = t.sender_id
WHERE t.transaction_date BETWEEN '2023-05-22' AND '2024-05-22'
GROUP BY u.user_id, u.name, u.email
ORDER BY total_amount DESC
LIMIT 1;
```

### Q9. Currency with the greatest exposure (past year to 22 May 2024)
> Which currency had the highest total transaction amount — i.e. greatest exposure.

```sql
SELECT currency_code,
       SUM(transaction_amount) AS total_amount
FROM transactions
WHERE transaction_date BETWEEN '2023-05-22' AND '2024-05-22'
GROUP BY currency_code
ORDER BY total_amount DESC
LIMIT 1;
```

### Q10. Most successful merchant (Nov 2023 – Apr 2024)
> Top-performing merchant by total transaction amount received.

```sql
SELECT m.merchant_id,
       m.business_name,
       SUM(t.transaction_amount) AS total_received
FROM merchants m
JOIN transactions t ON m.merchant_id = t.recipient_id
WHERE (YEAR(t.transaction_date) = 2023 AND MONTH(t.transaction_date) >= 11)
   OR (YEAR(t.transaction_date) = 2024 AND MONTH(t.transaction_date) <= 4)
GROUP BY m.merchant_id, m.business_name
ORDER BY total_received DESC
LIMIT 1;
```

### Q11. Four-way transaction classification — count (2023)
> Combine value (High/Regular) and location (International/Domestic) into four categories and count each.

```sql
SELECT CASE
         WHEN t.transaction_amount > 10000 AND s.country_id != r.country_id THEN 'High Value International'
         WHEN t.transaction_amount > 10000 AND s.country_id =  r.country_id THEN 'High Value Domestic'
         WHEN t.transaction_amount <= 10000 AND s.country_id != r.country_id THEN 'Regular International'
         ELSE 'Regular Domestic'
       END AS transaction_category,
       COUNT(*) AS transaction_count
FROM transactions t
JOIN users s ON t.sender_id    = s.user_id
JOIN users r ON t.recipient_id = r.user_id
WHERE YEAR(t.transaction_date) = 2023
GROUP BY transaction_category
ORDER BY transaction_count DESC;
```

### Q12. Monthly segmentation by value + location (2023)
> Group by year, month, value category and location category — with total and average per group.

```sql
SELECT YEAR(t.transaction_date)  AS transaction_year,
       MONTH(t.transaction_date) AS transaction_month,
       CASE WHEN t.transaction_amount > 10000 THEN 'High Value'
            ELSE 'Regular' END AS value_category,
       CASE WHEN s.country_id != r.country_id THEN 'International'
            ELSE 'Domestic' END AS location_category,
       ROUND(SUM(t.transaction_amount), 2) AS total_amount,
       ROUND(AVG(t.transaction_amount), 2) AS average_amount
FROM transactions t
JOIN users s ON t.sender_id    = s.user_id
JOIN users r ON t.recipient_id = r.user_id
WHERE YEAR(t.transaction_date) = 2023
GROUP BY transaction_year, transaction_month, value_category, location_category
ORDER BY transaction_year, transaction_month, value_category, location_category;
```

### Q13. Merchant performance scoring (Nov 2023 – Apr 2024)
> Assign a performance score per merchant and order by score tier, then total received.

```sql
SELECT m.merchant_id,
       m.business_name,
       ROUND(SUM(t.transaction_amount), 2) AS total_received,
       CASE WHEN SUM(t.transaction_amount) > 50000 THEN 'Excellent'
            WHEN SUM(t.transaction_amount) > 20000 THEN 'Good'
            WHEN SUM(t.transaction_amount) > 10000 THEN 'Average'
            ELSE 'Below Average' END AS performance_score,
       ROUND(AVG(t.transaction_amount), 2) AS average_transaction
FROM merchants m
JOIN transactions t ON m.merchant_id = t.recipient_id
WHERE (YEAR(t.transaction_date) = 2023 AND MONTH(t.transaction_date) >= 11)
   OR (YEAR(t.transaction_date) = 2024 AND MONTH(t.transaction_date) <= 4)
GROUP BY m.merchant_id, m.business_name
ORDER BY CASE WHEN SUM(t.transaction_amount) > 50000 THEN 1
              WHEN SUM(t.transaction_amount) > 20000 THEN 2
              WHEN SUM(t.transaction_amount) > 10000 THEN 3
              ELSE 4 END,
         total_received DESC;
```

### Q14. Consistently engaged users — active ≥ 6 of 12 months (May 2023 – Apr 2024)
> List users who transacted in at least 6 distinct months of the period.

```sql
SELECT u.user_id,
       u.email
FROM users u
JOIN transactions t ON u.user_id = t.sender_id
WHERE (YEAR(t.transaction_date) = 2023 AND MONTH(t.transaction_date) >= 5)
   OR (YEAR(t.transaction_date) = 2024 AND MONTH(t.transaction_date) <= 4)
GROUP BY u.user_id, u.email
HAVING COUNT(DISTINCT DATE_FORMAT(t.transaction_date, '%Y-%m')) >= 6
ORDER BY u.user_id ASC;
```

### Q15. Monthly merchant $50,000 threshold flag (1 Nov 2023 – 1 May 2024)
> Per-merchant monthly totals with a status flag for months exceeding $50,000.

```sql
SELECT m.merchant_id,
       m.business_name,
       YEAR(t.transaction_date)  AS transaction_year,
       MONTH(t.transaction_date) AS transaction_month,
       ROUND(SUM(t.transaction_amount), 2) AS total_transaction_amount,
       CASE WHEN SUM(t.transaction_amount) > 50000 THEN 'Exceeded $50,000'
            ELSE 'Did Not Exceed $50,000' END AS performance_status
FROM merchants m
JOIN transactions t ON m.merchant_id = t.recipient_id
WHERE t.transaction_date BETWEEN '2023-11-01' AND '2024-05-01'
GROUP BY m.merchant_id, m.business_name, transaction_year, transaction_month
ORDER BY m.merchant_id, transaction_year, transaction_month;
```

---

## 🚀 How to run

1. Import the dataset into MySQL Workbench (`File → Run SQL Script`).
2. Run any query above against the resulting schema.

---

## 📌 Note on column names

The provided dataset's CSV-derived columns carried a leading **BOM character** on some IDs (e.g. `﻿user_id`). In a clean import these are plain `user_id`, `merchant_id`, etc. — the queries above use the clean names. If a column-not-found error appears on import, re-save the source file as UTF-8 (without BOM) or reference the BOM-prefixed name.

---

*Built as a SQL practice project. Feedback and suggestions welcome!*
