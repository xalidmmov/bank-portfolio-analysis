# Decisions Log

Every data issue found during exploration (Excel) and validation (SQL
Server) is recorded here:

what was found, how it was checked, what was decided, and why.

**General rules**

-   Raw data in `data/raw` is never modified.

-   Issues are flagged or isolated in SQL views, not deleted, unless
    stated otherwise.

-   Checks refer to `sql/03_data_quality_checks.sql`.

------------------------------------------------------------------------

## D1. Negative account balances

-   **Finding:** 17 accounts have a negative balance.

-   **Evidence:** Check 1.

-   **Decision:** Keep the accounts. Add flag `is_negative_balance` in
    `v_accounts_clean` and report them separately.

-   **Reason:** A negative balance can be a legitimate overdraft, so
    deleting would hide real behavior. The cause cannot be confirmed
    from the 8 tables used.

## D2. Customers without any account

-   **Finding:** 325 of 1,200 customers have no account.

-   **Evidence:** Check 2.

-   **Decision:** Keep them as a separate customer segment
    (`no_account`). Use `LEFT JOIN` in customer-level analysis. Exclude
    them from account-level averages.

-   **Reason:** Dropping them would understate the customer base.
    Including them in account metrics would distort averages.

## D3. Loans whose customer has no account

-   **Finding:** 83 of 300 loans belong to customers with no account.

-   **Evidence:** Check 3.

-   **Decision:** Keep all 300 loans. Add flag
    `loan_customer_has_account` and mention the limitation in the
    README.

-   **Reason:** Loan analysis does not depend on the account tables, so
    removing these loans would shrink an already small sample.

## D4. Account concentration

-   **Finding:** Customer 1 holds 59 accounts, customer 2 holds 27,
    customer 3 holds 17.

-   **Evidence:** Check 4.

-   **Decision:** Use medians next to averages. Run key metrics with and
    without the top customers as a sensitivity check.

-   **Reason:** A few customers hold a large share of accounts and can
    distort averages.

## D5. Account status does not match real activity

-   **Finding:** 141 accounts are closed or frozen, and 140 of them
    still have transactions in 2025.

-   **Evidence:** Check 5a and 5b.

-   **Decision:** Do not use `status` to define active or lost
    customers. Define activity from transactions. Drop the churn topic.

-   **Reason:** The status field is unreliable, so a churn proxy built
    on it would be misleading.

## D6. Accounts opened before the customer turned 18

-   **Finding:** 373 accounts were opened before the owner's 18th
    birthday.

-   **Evidence:** Check 6.

-   **Decision:** Keep the accounts. Add flag `opened_before_18` and
    mention it in age-based analysis.

-   **Reason:** These could be minor accounts or a data generation
    artifact. Either way, age-based conclusions need this caveat.

## D7. Balances match transactions (no issue)

-   **Finding:** 0 accounts have a balance that differs from the sum of
    their transactions (deposit and interest minus withdrawal and fee).

-   **Evidence:** Check 7.

-   **Decision:** Treat balances and transactions as internally
    consistent and use both without adjustment.

-   **Reason:** The check passed for all 2,000 accounts.

## D8. Loan status does not match repayment data

-   **Finding:** No loan has its principal fully repaid. Loans marked
    `paid_off` have repaid about 24% of the amount on average, similar
    to `active` (25%) and `defaulted` (24%).

-   **Evidence:** Check 8.

-   **Decision:** Treat `status` as a given label, not as a repayment
    outcome. Compare loan groups on loan attributes (amount, rate,
    term). Do not infer repayment success from `loan_payments`.

-   **Reason:** The payments table does not look like the full repayment
    history.

## D9. Payments after the nominal loan end date

-   **Finding:** 825 payments (16.5%) across 106 loans are dated after
    the loan's start date plus its term.

-   **Evidence:** Check 9.

-   **Decision:** Keep these payments and flag them in
    `v_loans_enriched`. Avoid conclusions that depend on payment timing.

-   **Reason:** Term and payment dates are inconsistent, so excluding
    rows would not fix the root issue.

## D10. Total payments above loan amount

-   **Finding:** 25 loans have total payments higher than the loan
    amount.

-   **Evidence:** Check 10.

-   **Decision:** No action. This is not treated as an error.

-   **Reason:** Principal repaid never exceeds the loan amount (Check
    8), so the difference is interest.

## D11. Customers hold accounts in several branches

-   **Finding:** 453 of 875 customers with accounts use more than one
    branch.

-   **Evidence:** Check 11.

-   **Decision:** Analyze accounts by the account's own `branch_id`. If
    a customer-level branch is needed, define it as the branch with the
    most accounts (ties go to the lowest branch id).

-   **Reason:** The data has no single "customer branch", so a rule must
    be chosen and stated.

## D12. Loans issued in a branch where the customer has no account

-   **Finding:** 274 of 300 loans were issued in a branch where the
    customer has no account (83 have no account at all, 191 have
    accounts only elsewhere).

-   **Evidence:** Check 12.

-   **Decision:** Analyze loans by `loans.branch_id` and accounts by
    `accounts.branch_id` separately. Do not mix the two in one branch
    metric.

-   **Reason:** Account branch and loan branch rarely coincide, so
    combining them would mislead.

## D13. Very few defaulted loans

-   **Finding:** Only 8 of 300 loans are defaulted.

-   **Evidence:** Excel loan pivot and SQL status counts.

-   **Decision:** No predictive model. Use descriptive comparison and a
    non-parametric test (Mann-Whitney U) and word conclusions as
    observations, not causes.

-   **Reason:** A sample of 8 is too small for a reliable model.

## D14. No NULLs or duplicates in key fields (no issue)

-   **Finding:** No NULLs in key columns and no duplicate emails, tax
    identifiers, account numbers, or loan numbers.

-   **Evidence:** Check 13.

-   **Decision:** No cleaning needed for these.

-   **Reason:** The checks returned 0.

## D15. Scope and limitations

-   **Excel sample:** The `transactions` sheet in Excel is a random
    sample of 5,000 rows, used only for exploration. All reported
    metrics are calculated in SQL on the full 100,000 rows.

-   **Churn:** The data has no churn column and the `status` field is
    unreliable (D5), so churn is out of scope.

-   **Synthetic data:** The dataset is synthetic, so findings describe
    this dataset and do not represent real bank behavior.
