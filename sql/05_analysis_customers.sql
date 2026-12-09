

USE bank_analysis;
GO

WITH med AS (
    SELECT DISTINCT type,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY balance) OVER (PARTITION BY type) AS median_balance
    FROM v_accounts_clean
)
SELECT a.type,
       COUNT(*)                   AS accounts,
       ROUND(AVG(a.balance), 0)   AS avg_balance,
       ROUND(m.median_balance, 0) AS median_balance,
       ROUND(100.0 * SUM(CASE WHEN a.status = 'closed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS closed_pct
FROM v_accounts_clean a
JOIN med m ON m.type = a.type
GROUP BY a.type, m.median_balance
ORDER BY accounts DESC;




SELECT YEAR([timestamp])      AS transaction_year,
       COUNT(*)               AS transactions,
       ROUND(SUM(amount), 0)  AS total_amount
FROM transactions
GROUP BY YEAR([timestamp])
ORDER BY transaction_year;
SELECT type,
       COUNT(*)               AS transactions,
       ROUND(SUM(amount), 0)  AS total_amount,
       ROUND(AVG(amount), 2)  AS avg_amount
FROM transactions
GROUP BY type
ORDER BY total_amount DESC;





WITH ranked AS (
    SELECT balance,
           NTILE(10) OVER (ORDER BY balance DESC) AS decile
    FROM accounts
)
SELECT decile,
       COUNT(*)               AS accounts,
       ROUND(SUM(balance), 0) AS total_balance,
       ROUND(100.0 * SUM(balance) / SUM(SUM(balance)) OVER (), 1) AS pct_of_total
FROM ranked
GROUP BY decile
ORDER BY decile;





WITH banded AS (
    SELECT customer_id, account_count, total_balance,
           CASE WHEN age_at_2025_end < 30 THEN '1) under 30'
                WHEN age_at_2025_end < 40 THEN '2) 30-39'
                WHEN age_at_2025_end < 50 THEN '3) 40-49'
                WHEN age_at_2025_end < 60 THEN '4) 50-59'
                WHEN age_at_2025_end < 70 THEN '5) 60-69'
                ELSE '6) 70+' END AS age_group
    FROM v_customer_360
)
SELECT age_group,
       COUNT(*) AS customers,
       SUM(CASE WHEN account_count > 0 THEN 1 ELSE 0 END) AS with_account,
       ROUND(100.0 * SUM(CASE WHEN account_count > 0 THEN 1 ELSE 0 END) / COUNT(*), 1) AS with_account_pct,
       ROUND(AVG(CASE WHEN account_count > 0 THEN total_balance END), 0) AS avg_balance_of_holders
FROM banded
GROUP BY age_group
ORDER BY age_group;







SELECT segment,
       COUNT(*)                                  AS customers,
       ROUND(AVG(total_balance), 0)              AS avg_balance,
       ROUND(AVG(transaction_count * 1.0), 1)    AS avg_transactions,
       ROUND(SUM(loan_total), 0)                 AS loan_amount_total
FROM v_customer_360
GROUP BY segment
ORDER BY customers DESC;


SELECT TOP 10
       customer_id,
       account_count,
       ROUND(total_balance, 0) AS total_balance,
       RANK() OVER (ORDER BY total_balance DESC) AS balance_rank,
       ROUND(100.0 * total_balance / SUM(total_balance) OVER (), 1) AS pct_of_bank_balance
FROM v_customer_360
ORDER BY total_balance DESC;