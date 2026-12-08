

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