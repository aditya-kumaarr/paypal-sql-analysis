-- ============================================================
-- PayPal Transactions — SQL Analytics Project
-- 16 business questions solved in MySQL
-- ============================================================

-- Q1a. Top 5 countries by total funds SENT (Q4 2023)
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

-- Q1b. Top 5 countries by total funds RECEIVED (Q4 2023)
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

-- Q2. Top 3 currencies by total converted (22 May 2023 - 22 May 2024)
SELECT currency_code,
       SUM(transaction_amount) AS total_converted
FROM transactions
WHERE transaction_date BETWEEN '2023-05-22' AND '2024-05-22'
GROUP BY currency_code
ORDER BY total_converted DESC
LIMIT 3;

-- Q3. Merchant total received + average transaction (Nov 2023 - Apr 2024)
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

-- Q4. High Value vs Regular transactions - total amount (2023)
SELECT CASE WHEN transaction_amount > 10000 THEN 'High Value'
            ELSE 'Regular'
       END AS transaction_category,
       SUM(transaction_amount) AS total_amount
FROM transactions
WHERE YEAR(transaction_date) = 2023
GROUP BY transaction_category
ORDER BY total_amount DESC;

-- Q5. International vs Domestic transactions - count (Q1 2024)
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

-- Q6. Users with average transaction > $5,000 (1 Nov 2023 - 1 May 2024)
SELECT u.user_id,
       u.email,
       ROUND(AVG(t.transaction_amount), 2) AS avg_amount
FROM users u
JOIN transactions t ON u.user_id = t.sender_id
WHERE t.transaction_date BETWEEN '2023-11-01' AND '2024-05-01'
GROUP BY u.user_id, u.email
HAVING avg_amount > 5000
ORDER BY u.user_id ASC;

-- Q7. Monthly transaction report (2023)
SELECT YEAR(transaction_date)  AS transaction_year,
       MONTH(transaction_date) AS transaction_month,
       SUM(transaction_amount) AS total_amount
FROM transactions
WHERE YEAR(transaction_date) = 2023
GROUP BY transaction_year, transaction_month
ORDER BY transaction_year, transaction_month;

-- Q8. Most valuable customer (22 May 2023 - 22 May 2024)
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

-- Q9. Currency with the greatest exposure (past year to 22 May 2024)
SELECT currency_code,
       SUM(transaction_amount) AS total_amount
FROM transactions
WHERE transaction_date BETWEEN '2023-05-22' AND '2024-05-22'
GROUP BY currency_code
ORDER BY total_amount DESC
LIMIT 1;

-- Q10. Most successful merchant (Nov 2023 - Apr 2024)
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

-- Q11. Four-way transaction classification - count (2023)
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

-- Q12. Monthly segmentation by value + location (2023)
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

-- Q13. Merchant performance scoring (Nov 2023 - Apr 2024)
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

-- Q14. Consistently engaged users - active >= 6 of 12 months (May 2023 - Apr 2024)
SELECT u.user_id,
       u.email
FROM users u
JOIN transactions t ON u.user_id = t.sender_id
WHERE (YEAR(t.transaction_date) = 2023 AND MONTH(t.transaction_date) >= 5)
   OR (YEAR(t.transaction_date) = 2024 AND MONTH(t.transaction_date) <= 4)
GROUP BY u.user_id, u.email
HAVING COUNT(DISTINCT DATE_FORMAT(t.transaction_date, '%Y-%m')) >= 6
ORDER BY u.user_id ASC;

-- Q15. Monthly merchant $50,000 threshold flag (1 Nov 2023 - 1 May 2024)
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
