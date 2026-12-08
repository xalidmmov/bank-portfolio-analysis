
USE bank_analysis;
GO

CREATE OR ALTER VIEW v_accounts_clean AS
SELECT a.id            AS account_id,
       a.account_number,
       a.customer_id,
       a.branch_id,
       a.type,
       a.status,
       a.opened_date,
       a.balance,
       CASE WHEN a.balance < 0 THEN 1 ELSE 0 END AS is_negative_balance,
       CASE WHEN a.opened_date < DATEADD(YEAR, 18, c.date_of_birth) THEN 1 ELSE 0 END AS opened_before_18,
       CASE WHEN a.status <> 'open'
             AND EXISTS (SELECT 1 FROM transactions t
                         WHERE t.account_id = a.id
                           AND t.[timestamp] >= '2025-01-01')
            THEN 1 ELSE 0 END AS non_open_with_2025_activity
FROM accounts a
JOIN customers c ON c.id = a.customer_id;
GO

CREATE OR ALTER VIEW v_loans_enriched AS
SELECT l.id AS loan_id,
       l.customer_id,
       l.branch_id,
       l.amount,
       l.interest_rate,
       l.term_months,
       l.start_date,
       l.status,
       p.payments_count,
       p.total_paid,
       p.principal_paid_total,
       p.interest_paid_total,
       p.principal_paid_total * 1.0 / l.amount AS share_principal_repaid,
       CASE WHEN EXISTS (SELECT 1 FROM accounts a WHERE a.customer_id = l.customer_id)
            THEN 1 ELSE 0 END AS loan_customer_has_account,
       CASE WHEN p.late_payments > 0 THEN 1 ELSE 0 END AS has_payments_after_term
FROM loans l
LEFT JOIN (
    SELECT lp.loan_id,
           COUNT(*)                AS payments_count,
           SUM(lp.amount)          AS total_paid,
           SUM(lp.principal_paid)  AS principal_paid_total,
           SUM(lp.interest_paid)   AS interest_paid_total,
           SUM(CASE WHEN lp.payment_date > DATEADD(MONTH, l2.term_months, l2.start_date)
                    THEN 1 ELSE 0 END) AS late_payments
    FROM loan_payments lp
    JOIN loans l2 ON l2.id = lp.loan_id
    GROUP BY lp.loan_id
) p ON p.loan_id = l.id;
GO

CREATE OR ALTER VIEW v_customer_360 AS
WITH acc_agg AS (
    SELECT customer_id, COUNT(*) AS account_count, SUM(balance) AS total_balance
    FROM accounts
    GROUP BY customer_id
),
txn_agg AS (
    SELECT a.customer_id, COUNT(*) AS transaction_count
    FROM transactions t
    JOIN accounts a ON a.id = t.account_id
    GROUP BY a.customer_id
),
loan_agg AS (
    SELECT customer_id, COUNT(*) AS loan_count, SUM(amount) AS loan_total
    FROM loans
    GROUP BY customer_id
)
SELECT c.id AS customer_id,
       DATEDIFF(YEAR, c.date_of_birth, '2025-12-31') AS age_at_2025_end,
       ISNULL(acc_agg.account_count, 0)     AS account_count,
       ISNULL(acc_agg.total_balance, 0)     AS total_balance,
       ISNULL(txn_agg.transaction_count, 0) AS transaction_count,
       ISNULL(loan_agg.loan_count, 0)       AS loan_count,
       ISNULL(loan_agg.loan_total, 0)       AS loan_total,
       CASE WHEN acc_agg.customer_id IS NULL AND loan_agg.customer_id IS NULL THEN 'no_account_no_loan'
            WHEN acc_agg.customer_id IS NULL THEN 'loan_only'
            WHEN loan_agg.customer_id IS NULL THEN 'account_only'
            ELSE 'account_and_loan' END AS segment
FROM customers c
LEFT JOIN acc_agg  ON acc_agg.customer_id  = c.id
LEFT JOIN txn_agg  ON txn_agg.customer_id  = c.id
LEFT JOIN loan_agg ON loan_agg.customer_id = c.id;
GO

-- Verification (expected values are in the comments)
SELECT COUNT(*)                                AS accounts_rows,                -- 2000
       SUM(is_negative_balance)                AS negative_balance,             -- 17
       SUM(opened_before_18)                   AS opened_before_18,             -- 373
       SUM(non_open_with_2025_activity)        AS non_open_with_2025_activity   -- 140
FROM v_accounts_clean;

SELECT COUNT(*)                                AS loans_rows,                  
       SUM(loan_customer_has_account)          AS loans_with_account,          
       SUM(has_payments_after_term)            AS loans_with_late_payments     
FROM v_loans_enriched;

SELECT COUNT(*)                                AS customers_rows,              
       SUM(account_count)                      AS accounts_total,               
       SUM(total_balance)                      AS balance_total,               
       SUM(transaction_count)                  AS transactions_total,           
       SUM(loan_count)                         AS loans_total,                 
       SUM(loan_total)                         AS loan_amount_total             
FROM v_customer_360;

SELECT segment, COUNT(*) AS customers
FROM v_customer_360
GROUP BY segment;                                                               