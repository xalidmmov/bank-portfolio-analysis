

USE bank_analysis;
GO


WITH grp AS (
    SELECT CASE WHEN type = 'business' THEN 'business' ELSE 'other' END AS account_group,
           balance
    FROM v_accounts_clean
)
SELECT DISTINCT account_group,
       COUNT(*) OVER (PARTITION BY account_group)                                              AS accounts,
       ROUND(AVG(balance) OVER (PARTITION BY account_group), 0)                                AS avg_balance,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY balance)
             OVER (PARTITION BY account_group), 0)                                             AS median_balance
FROM grp
ORDER BY account_group;


WITH holders AS (
    SELECT CASE WHEN account_count <= 3 THEN '1-3 accounts' ELSE '4+ accounts' END AS holder_group
    FROM v_customer_360
    WHERE account_count > 0
)
SELECT holder_group,
       COUNT(*)                                            AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)  AS pct_of_holders
FROM holders
GROUP BY holder_group
ORDER BY holder_group;


WITH grp AS (
    SELECT CASE WHEN status = 'defaulted' THEN 'defaulted' ELSE 'not_defaulted' END AS loan_group,
           amount
    FROM v_loans_enriched
)
SELECT loan_group,
       COUNT(*)                AS loans,
       ROUND(AVG(amount), 0)   AS avg_amount
FROM grp
GROUP BY loan_group
ORDER BY loan_group;


SELECT a.type,
       COUNT(DISTINCT a.account_id)                                                    AS accounts,
       COUNT(*)                                                                        AS transactions,
       ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT a.account_id), 1)                         AS transactions_per_account,
       ROUND(AVG(t.amount), 0)                                                         AS avg_amount,
       ROUND(100.0 * SUM(CASE WHEN t.type = 'deposit' THEN 1 ELSE 0 END) / COUNT(*), 1) AS deposit_share_pct
FROM transactions t
JOIN v_accounts_clean a ON a.account_id = t.account_id
GROUP BY a.type
ORDER BY a.type;


WITH act AS (
    SELECT account_id, COUNT(*) AS txns_2025
    FROM transactions
    WHERE [timestamp] >= '2025-01-01'
    GROUP BY account_id
)
SELECT a.status,
       COUNT(*)                                                        AS accounts,
       SUM(CASE WHEN act.account_id IS NOT NULL THEN 1 ELSE 0 END)     AS with_2025_activity,
       ROUND(AVG(ISNULL(act.txns_2025, 0) * 1.0), 1)                   AS avg_txns_2025
FROM v_accounts_clean a
LEFT JOIN act ON act.account_id = a.account_id
GROUP BY a.status
ORDER BY accounts DESC;


SELECT COUNT(*)                                                                      AS customers,
       SUM(CASE WHEN account_count = 0 THEN 1 ELSE 0 END)                            AS without_account,
       ROUND(100.0 * SUM(CASE WHEN account_count = 0 THEN 1 ELSE 0 END) / COUNT(*), 1) AS without_account_pct,
       SUM(CASE WHEN account_count = 0 AND loan_count > 0 THEN 1 ELSE 0 END)         AS without_account_but_with_loan
FROM v_customer_360;