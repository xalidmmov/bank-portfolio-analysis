

USE bank_analysis;
GO


CREATE OR ALTER VIEW v_pbi_branches AS
SELECT id   AS branch_id,
       name AS branch_name
FROM branches;
GO


CREATE OR ALTER VIEW v_pbi_customers AS
SELECT customer_id,
       age_at_2025_end,
       CASE WHEN age_at_2025_end < 30 THEN '1) under 30'
            WHEN age_at_2025_end < 40 THEN '2) 30-39'
            WHEN age_at_2025_end < 50 THEN '3) 40-49'
            WHEN age_at_2025_end < 60 THEN '4) 50-59'
            WHEN age_at_2025_end < 70 THEN '5) 60-69'
            ELSE '6) 70+' END AS age_group,
       account_count,
       total_balance,
       transaction_count,
       loan_count,
       loan_total,
       segment
FROM v_customer_360;
GO


CREATE OR ALTER VIEW v_pbi_accounts AS
SELECT account_id,
       customer_id,
       branch_id,
       type AS account_type,
       status,
       opened_date,
       YEAR(opened_date) AS opened_year,
       balance,
       is_negative_balance,
       opened_before_18,
       non_open_with_2025_activity
FROM v_accounts_clean;
GO

CREATE OR ALTER VIEW v_pbi_transactions AS
SELECT id                          AS transaction_id,
       account_id,
       CAST([timestamp] AS DATE)   AS transaction_date,
       amount,
       type                        AS transaction_type,
       description,
       CASE WHEN type IN ('deposit', 'interest') THEN amount ELSE -amount END AS signed_amount
FROM transactions;
GO

CREATE OR ALTER VIEW v_pbi_loans AS
SELECT loan_id,
       customer_id,
       branch_id,
       amount,
       interest_rate,
       term_months,
       start_date,
       YEAR(start_date) AS start_year,
       status,
       payments_count,
       total_paid,
       principal_paid_total,
       interest_paid_total,
       share_principal_repaid,
       loan_customer_has_account,
       has_payments_after_term
FROM v_loans_enriched;
GO


SELECT 'v_pbi_branches' AS view_name, COUNT(*) AS row_count FROM v_pbi_branches          -- 20
UNION ALL SELECT 'v_pbi_customers',    COUNT(*) FROM v_pbi_customers                     -- 1200
UNION ALL SELECT 'v_pbi_accounts',     COUNT(*) FROM v_pbi_accounts                      -- 2000
UNION ALL SELECT 'v_pbi_transactions', COUNT(*) FROM v_pbi_transactions                  -- 100000
UNION ALL SELECT 'v_pbi_loans',        COUNT(*) FROM v_pbi_loans;                        -- 300

SELECT ROUND(SUM(signed_amount), 2) AS net_flow_total,   -- 53518448.92 (equals the total account balance)
       MIN(transaction_date)        AS first_date,       -- 2021-01-01
       MAX(transaction_date)        AS last_date         -- 2025-12-31
FROM v_pbi_transactions;