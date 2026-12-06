-- 01_create_schema.sql
-- Bank portfolio analysis: database and tables (8 tables used in the project)

USE master;
GO
IF DB_ID('bank_analysis') IS NOT NULL
BEGIN
    ALTER DATABASE bank_analysis SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE bank_analysis;
END;
GO
CREATE DATABASE bank_analysis;
GO
USE bank_analysis;
GO

CREATE TABLE branches (
    id              INT PRIMARY KEY,
    email           VARCHAR(100),
    name            VARCHAR(100),
    phone           VARCHAR(20),
    routing_number  VARCHAR(10)
);

CREATE TABLE customers (
    id              INT PRIMARY KEY,
    date_of_birth   DATE,
    email           VARCHAR(100),
    first_name      VARCHAR(50),
    last_name       VARCHAR(50),
    phone           VARCHAR(20),
    tax_identifier  VARCHAR(20)
);

CREATE TABLE addresses (
    id              INT PRIMARY KEY,
    city            VARCHAR(50),
    country         VARCHAR(50),
    customer_id     INT,
    postal_code     CHAR(5),
    state           CHAR(2),
    street          VARCHAR(100),
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

CREATE TABLE accounts (
    id              INT PRIMARY KEY,
    account_number  CHAR(10),
    balance         DECIMAL(14,2),
    branch_id       INT,
    customer_id     INT,
    opened_date     DATE,
    status          VARCHAR(10),
    type            VARCHAR(10),
    FOREIGN KEY (branch_id)   REFERENCES branches(id),
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

CREATE TABLE transactions (
    id              INT PRIMARY KEY,
    account_id      INT,
    amount          DECIMAL(12,2),
    description     VARCHAR(30),
    [timestamp]     DATETIME,
    type            VARCHAR(15),
    FOREIGN KEY (account_id) REFERENCES accounts(id)
);
CREATE INDEX idx_transactions_timestamp ON transactions([timestamp]);

CREATE TABLE loans (
    id              INT PRIMARY KEY,
    amount          DECIMAL(12,2),
    branch_id       INT,
    customer_id     INT,
    interest_rate   DECIMAL(5,2),
    loan_number     VARCHAR(20),
    start_date      DATE,
    status          VARCHAR(15),
    term_months     INT,
    FOREIGN KEY (branch_id)   REFERENCES branches(id),
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

CREATE TABLE loan_payments (
    id              INT PRIMARY KEY,
    amount          DECIMAL(12,2),
    interest_paid   DECIMAL(12,2),
    loan_id         INT,
    payment_date    DATE,
    principal_paid  DECIMAL(12,2),
    FOREIGN KEY (loan_id) REFERENCES loans(id)
);

CREATE TABLE credit_lines (
    id              INT PRIMARY KEY,
    balance         DECIMAL(12,2),
    credit_limit    DECIMAL(12,2),
    customer_id     INT,
    interest_rate   DECIMAL(5,2),
    status          VARCHAR(10),
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);
GO