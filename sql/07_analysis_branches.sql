

USE bank_analysis;
GO


SELECT b.id   AS branch_id,
       b.name AS branch_name,
       COUNT(*)                                                         AS accounts,
       ROUND(SUM(a.balance), 0)                                         AS total_balance,
       ROUND(AVG(a.balance), 0)                                         AS avg_balance,
       ROUND(100.0 * SUM(a.balance) / SUM(SUM(a.balance)) OVER (), 1)   AS pct_of_bank_balance,
       RANK() OVER (ORDER BY SUM(a.balance) DESC)                       AS balance_rank
FROM v_accounts_clean a
JOIN branches b ON b.id = a.branch_id
GROUP BY b.id, b.name
ORDER BY balance_rank;

SELECT b.id   AS branch_id,
       b.name AS branch_name,
       COUNT(*)                                                      AS loans,
       ROUND(SUM(l.amount), 0)                                       AS total_loan_amount,
       ROUND(AVG(l.amount), 0)                                       AS avg_loan_amount,
       SUM(CASE WHEN l.status = 'defaulted' THEN 1 ELSE 0 END)       AS defaulted,
       RANK() OVER (ORDER BY SUM(l.amount) DESC)                     AS amount_rank
FROM v_loans_enriched l
JOIN branches b ON b.id = l.branch_id
GROUP BY b.id, b.name
ORDER BY amount_rank;


WITH counts AS (
    SELECT customer_id, branch_id, COUNT(*) AS accounts_in_branch
    FROM accounts
    GROUP BY customer_id, branch_id
),
ranked AS (
    SELECT customer_id, branch_id,
           ROW_NUMBER() OVER (PARTITION BY customer_id
                              ORDER BY accounts_in_branch DESC, branch_id ASC) AS rn
    FROM counts
)
SELECT b.id   AS branch_id,
       b.name AS branch_name,
       COUNT(*)                                           AS home_customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers
FROM ranked r
JOIN branches b ON b.id = r.branch_id
WHERE r.rn = 1
GROUP BY b.id, b.name
ORDER BY home_customers DESC;


SELECT b.id   AS branch_id,
       b.name AS branch_name,
       COUNT(DISTINCT a.account_id)                                      AS accounts,
       COUNT(*)                                                          AS transactions,
       ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT a.account_id), 1)           AS transactions_per_account,
       ROUND(SUM(t.amount), 0)                                           AS volume
FROM transactions t
JOIN v_accounts_clean a ON a.account_id = t.account_id
JOIN branches b ON b.id = a.branch_id
GROUP BY b.id, b.name
ORDER BY transactions_per_account DESC;