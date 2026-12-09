

USE bank_analysis;
GO


SELECT status,
       COUNT(*)                                                    AS loans,
       ROUND(SUM(amount), 0)                                       AS total_amount,
       ROUND(100.0 * SUM(amount) / SUM(SUM(amount)) OVER (), 1)    AS pct_of_portfolio,
       ROUND(AVG(amount), 0)                                       AS avg_amount,
       ROUND(AVG(interest_rate), 2)                                AS avg_rate,
       ROUND(AVG(term_months * 1.0), 1)                            AS avg_term_months
FROM v_loans_enriched
GROUP BY status
ORDER BY loans DESC;


WITH grp AS (
    SELECT CASE WHEN status = 'defaulted' THEN 'defaulted' ELSE 'not_defaulted' END AS loan_group,
           amount, interest_rate, term_months
    FROM v_loans_enriched
),
med AS (
    SELECT DISTINCT loan_group,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY amount)        OVER (PARTITION BY loan_group) AS median_amount,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY interest_rate) OVER (PARTITION BY loan_group) AS median_rate,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY term_months)   OVER (PARTITION BY loan_group) AS median_term
    FROM grp
)
SELECT g.loan_group,
       COUNT(*)                          AS loans,
       ROUND(AVG(g.amount), 0)           AS avg_amount,
       ROUND(m.median_amount, 0)         AS median_amount,
       ROUND(AVG(g.interest_rate), 2)    AS avg_rate,
       ROUND(m.median_rate, 2)           AS median_rate,
       ROUND(AVG(g.term_months * 1.0), 1) AS avg_term,
       m.median_term
FROM grp g
JOIN med m ON m.loan_group = g.loan_group
GROUP BY g.loan_group, m.median_amount, m.median_rate, m.median_term
ORDER BY g.loan_group;

SELECT loan_customer_has_account,
       COUNT(*)                                                   AS loans,
       ROUND(SUM(amount), 0)                                      AS total_amount,
       ROUND(AVG(amount), 0)                                      AS avg_amount,
       ROUND(AVG(interest_rate), 2)                               AS avg_rate,
       SUM(CASE WHEN status = 'defaulted' THEN 1 ELSE 0 END)      AS defaulted,
       SUM(CASE WHEN status = 'paid_off'  THEN 1 ELSE 0 END)      AS paid_off
FROM v_loans_enriched
GROUP BY loan_customer_has_account
ORDER BY loan_customer_has_account;


WITH sized AS (
    SELECT amount, interest_rate, status,
           NTILE(4) OVER (ORDER BY amount DESC) AS size_quartile
    FROM v_loans_enriched
)
SELECT size_quartile,
       COUNT(*)                     AS loans,
       ROUND(MIN(amount), 0)        AS min_amount,
       ROUND(MAX(amount), 0)        AS max_amount,
       ROUND(AVG(amount), 0)        AS avg_amount,
       ROUND(AVG(interest_rate), 2) AS avg_rate,
       SUM(CASE WHEN status = 'defaulted' THEN 1 ELSE 0 END) AS defaulted
FROM sized
GROUP BY size_quartile
ORDER BY size_quartile;


SELECT status,
       COUNT(*)                                                         AS loans,
       ROUND(AVG(payments_count * 1.0), 1)                              AS avg_payments,
       ROUND(SUM(total_paid), 0)                                        AS total_paid,
       ROUND(100.0 * SUM(interest_paid_total) / SUM(total_paid), 1)     AS interest_share_pct
FROM v_loans_enriched
GROUP BY status
ORDER BY loans DESC;