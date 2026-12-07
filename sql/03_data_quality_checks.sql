USE bank_analysis;
GO


SELECT COUNT(*) AS negative_balance_accounts
FROM accounts
WHERE balance < 0;


SELECT COUNT(*) AS customers_without_accounts
FROM customers c
LEFT JOIN accounts a ON a.customer_id = c.id
WHERE a.id IS NULL;


SELECT COUNT(*) AS loans_without_account
FROM loans l
WHERE NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.customer_id = l.customer_id
);
SELECT TOP 5 customer_id, COUNT(*) AS account_count
FROM accounts
GROUP BY customer_id
ORDER BY account_count DESC;

SELECT COUNT(*) AS non_open_accounts
FROM accounts
WHERE status <> 'open';


SELECT COUNT(DISTINCT a.id) AS non_open_with_2025_activity
FROM accounts a
JOIN transactions t ON t.account_id = a.id
WHERE a.status <> 'open'
  AND t.[timestamp] >= '2025-01-01';

SELECT COUNT(*) AS accounts_opened_before_18
FROM accounts a
JOIN customers c ON c.id = a.customer_id
WHERE a.opened_date < DATEADD(YEAR, 18, c.date_of_birth);

SELECT COUNT(*) AS accounts_with_mismatch
FROM (
    SELECT a.id, a.balance,
           SUM(CASE WHEN t.type IN ('deposit', 'interest') THEN t.amount ELSE -t.amount END) AS net
    FROM accounts a
    JOIN transactions t ON t.account_id = a.id
    GROUP BY a.id, a.balance
) x
WHERE ABS(x.balance - x.net) > 1;

SELECT l.status,
       COUNT(*) AS loans,
       SUM(CASE WHEN p.principal_paid_total >= l.amount THEN 1 ELSE 0 END) AS fully_repaid,
       ROUND(AVG(p.principal_paid_total * 1.0 / l.amount), 2) AS avg_share_repaid
FROM loans l
JOIN (
    SELECT loan_id, SUM(principal_paid) AS principal_paid_total
    FROM loan_payments
    GROUP BY loan_id
) p ON p.loan_id = l.id
GROUP BY l.status;


SELECT COUNT(*) AS payments_after_term_end,
       COUNT(DISTINCT lp.loan_id) AS loans_affected
FROM loan_payments lp
JOIN loans l ON l.id = lp.loan_id
WHERE lp.payment_date > DATEADD(MONTH, l.term_months, l.start_date);

SELECT COUNT(*) AS loans_overpaid_in_total
FROM loans l
JOIN (
    SELECT loan_id, SUM(amount) AS paid_total
    FROM loan_payments
    GROUP BY loan_id
) p ON p.loan_id = l.id
WHERE p.paid_total > l.amount;


SELECT COUNT(*) AS customers_in_multiple_branches
FROM (
    SELECT customer_id
    FROM accounts
    GROUP BY customer_id
    HAVING COUNT(DISTINCT branch_id) > 1
) x;


SELECT COUNT(*) AS loans_without_account_in_branch
FROM loans l
WHERE NOT EXISTS (
    SELECT 1
    FROM accounts a
    WHERE a.customer_id = l.customer_id
      AND a.branch_id = l.branch_id
);