-- 02_import_data.sql
-- Loads the 8 CSV files into bank_analysis.
-- Note: CSV copies are read from C:\bank_data (originals stay in data\raw).

USE bank_analysis;
GO

-- Clear tables (child tables first) so the script can be re-run safely
DELETE FROM loan_payments;
DELETE FROM credit_lines;
DELETE FROM transactions;
DELETE FROM loans;
DELETE FROM accounts;
DELETE FROM addresses;
DELETE FROM customers;
DELETE FROM branches;
GO

-- Load parent tables first, then the tables that reference them
BULK INSERT branches      FROM 'C:\bank_data\branches.csv'      WITH (FORMAT = 'CSV', FIRSTROW = 2, TABLOCK);
BULK INSERT customers     FROM 'C:\bank_data\customers.csv'     WITH (FORMAT = 'CSV', FIRSTROW = 2, TABLOCK);
BULK INSERT addresses     FROM 'C:\bank_data\addresses.csv'     WITH (FORMAT = 'CSV', FIRSTROW = 2, TABLOCK);
BULK INSERT accounts      FROM 'C:\bank_data\accounts.csv'      WITH (FORMAT = 'CSV', FIRSTROW = 2, TABLOCK);
BULK INSERT transactions  FROM 'C:\bank_data\transactions.csv'  WITH (FORMAT = 'CSV', FIRSTROW = 2, TABLOCK);
BULK INSERT loans         FROM 'C:\bank_data\loans.csv'         WITH (FORMAT = 'CSV', FIRSTROW = 2, TABLOCK);
BULK INSERT loan_payments FROM 'C:\bank_data\loan_payments.csv' WITH (FORMAT = 'CSV', FIRSTROW = 2, TABLOCK);
BULK INSERT credit_lines  FROM 'C:\bank_data\credit_lines.csv'  WITH (FORMAT = 'CSV', FIRSTROW = 2, TABLOCK);
GO