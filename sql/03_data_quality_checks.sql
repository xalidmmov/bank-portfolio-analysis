USE bank_analysis;
GO

-- Check 1: accounts with a negative balance (expected: 17)
SELECT COUNT(*) AS negative_balance_accounts
FROM accounts
WHERE balance < 0;

-- Check 2: customers who have no account (expected: 325)
SELECT COUNT(*) AS customers_without_accounts
FROM customers c
LEFT JOIN accounts a ON a.customer_id = c.id
WHERE a.id IS NULL;

-- Check 3: loans whose customer has no account (expected: 83)
SELECT COUNT(*) AS loans_without_account
FROM loans l
WHERE NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.customer_id = l.customer_id
);