USE bank_analysis;

SELECT 'branches' AS table_name, COUNT(*) AS row_count FROM branches
UNION ALL SELECT 'customers',     COUNT(*) FROM customers
UNION ALL SELECT 'addresses',     COUNT(*) FROM addresses
UNION ALL SELECT 'accounts',      COUNT(*) FROM accounts
UNION ALL SELECT 'transactions',  COUNT(*) FROM transactions
UNION ALL SELECT 'loans',         COUNT(*) FROM loans
UNION ALL SELECT 'loan_payments', COUNT(*) FROM loan_payments
UNION ALL SELECT 'credit_lines',  COUNT(*) FROM credit_lines;

-- Cross-check with the Excel pivot
SELECT type, COUNT(*) AS accounts, SUM(balance) AS total_balance
FROM accounts
GROUP BY type;