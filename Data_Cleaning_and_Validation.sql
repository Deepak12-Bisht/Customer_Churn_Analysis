-- ================================================================
-- BANK CUSTOMER CHURN ANALYSIS
-- Author: Deepak Bisht
-- Part 1: Data profiling, cleaning, validation and reconciliation
-- Database: MySQL 8.0+
-- ================================================================
-- Source: the original project SQL supplied by Deepak Bisht.
-- Run sections in order, in a fresh project database.
-- Import raw_customer_info and raw_account_info from the CSV files
-- using MySQL Workbench before running Section 2.
-- Import raw columns as TEXT to preserve their original values.
-- STOP at Section 5 and resolve any exceptions before casting.
-- Do not rerun the create/alter sections against completed tables.
-- Original raw tables are preserved.
-- ================================================================

-- 1. Database setup
CREATE DATABASE IF NOT EXISTS bank_churn_analysis;
USE bank_churn_analysis;

-- 2. Data profiling and staging

DESCRIBE raw_customer_info;
DESCRIBE raw_account_info;

SELECT 'Raw Customer' AS Table_Name, COUNT(*) AS Total_Records
FROM raw_customer_info
UNION ALL
SELECT 'Raw Account', COUNT(*) FROM raw_account_info;

-- Preview monetary formatting before cleaning.
SELECT Balance,
       REGEXP_REPLACE(TRIM(Balance), '[,$€£[:space:]]', '') AS Clean_Balance
FROM raw_account_info
LIMIT 50;

SELECT EstimatedSalary,
       REGEXP_REPLACE(TRIM(EstimatedSalary), '[,$€£[:space:]]', '') AS Clean_Salary
FROM raw_customer_info
LIMIT 50;

-- Create separate staging copies and remove exact full-row duplicates.
-- SELECT DISTINCT uses MySQL's string comparison rules.
-- Conflicting records with the same ID must be investigated; do not
-- delete an arbitrary record just because its CustomerId repeats.

CREATE TABLE clean_customer_info LIKE raw_customer_info;
INSERT INTO clean_customer_info
SELECT DISTINCT * FROM raw_customer_info;

CREATE TABLE clean_account_info LIKE raw_account_info;
INSERT INTO clean_account_info
SELECT DISTINCT * FROM raw_account_info;

-- Verify row counts after duplicate removal.
SELECT 'Raw Customer' AS Table_Name, COUNT(*) AS Total_Records
FROM raw_customer_info
UNION ALL
SELECT 'Clean Customer', COUNT(*) FROM clean_customer_info
UNION ALL
SELECT 'Raw Account', COUNT(*) FROM raw_account_info
UNION ALL
SELECT 'Clean Account', COUNT(*) FROM clean_account_info;

-- 3. Standardize the incorrect CustomerId header, if present.
-- The original import contained a malformed UTF-8 BOM header.
-- If a different malformed header exists, rename it manually.

SET @ddl = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = DATABASE()
          AND table_name = 'clean_customer_info'
          AND column_name = 'ï»¿CustomerId'
    ),
    'ALTER TABLE clean_customer_info RENAME COLUMN `ï»¿CustomerId` TO CustomerId',
    'SELECT ''Customer header already standard'' AS Status'
);
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = DATABASE()
          AND table_name = 'clean_account_info'
          AND column_name = 'ï»¿CustomerId'
    ),
    'ALTER TABLE clean_account_info RENAME COLUMN `ï»¿CustomerId` TO CustomerId',
    'SELECT ''Account header already standard'' AS Status'
);
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

DESCRIBE clean_customer_info;
DESCRIBE clean_account_info;

-- Profile duplicate IDs, missing values and categorical data.

SELECT CustomerId, COUNT(*) AS Occurrences
FROM clean_customer_info
GROUP BY CustomerId
HAVING COUNT(*) > 1;

SELECT CustomerId, COUNT(*) AS Occurrences
FROM clean_account_info
GROUP BY CustomerId
HAVING COUNT(*) > 1;

SELECT
    SUM(CASE WHEN CustomerId IS NULL OR TRIM(CustomerId) = '' THEN 1 ELSE 0 END) AS Missing_ID,
    SUM(CASE WHEN Surname IS NULL OR TRIM(Surname) = '' THEN 1 ELSE 0 END) AS Missing_Surname,
    SUM(CASE WHEN CreditScore IS NULL OR TRIM(CreditScore) = '' THEN 1 ELSE 0 END) AS Missing_CreditScore,
    SUM(CASE WHEN Geography IS NULL OR TRIM(Geography) = '' THEN 1 ELSE 0 END) AS Missing_Geography,
    SUM(CASE WHEN Gender IS NULL OR TRIM(Gender) = '' THEN 1 ELSE 0 END) AS Missing_Gender,
    SUM(CASE WHEN Age IS NULL OR TRIM(Age) = '' THEN 1 ELSE 0 END) AS Missing_Age,
    SUM(CASE WHEN Tenure IS NULL OR TRIM(Tenure) = '' THEN 1 ELSE 0 END) AS Missing_Tenure,
    SUM(CASE WHEN EstimatedSalary IS NULL OR TRIM(EstimatedSalary) = '' THEN 1 ELSE 0 END) AS Missing_Salary
FROM clean_customer_info;

SELECT
    SUM(CASE WHEN CustomerId IS NULL OR TRIM(CustomerId) = '' THEN 1 ELSE 0 END) AS Missing_ID,
    SUM(CASE WHEN Balance IS NULL OR TRIM(Balance) = '' THEN 1 ELSE 0 END) AS Missing_Balance,
    SUM(CASE WHEN NumOfProducts IS NULL OR TRIM(NumOfProducts) = '' THEN 1 ELSE 0 END) AS Missing_Products,
    SUM(CASE WHEN HasCrCard IS NULL OR TRIM(HasCrCard) = '' THEN 1 ELSE 0 END) AS Missing_CreditCard,
    SUM(CASE WHEN Tenure IS NULL OR TRIM(Tenure) = '' THEN 1 ELSE 0 END) AS Missing_Tenure,
    SUM(CASE WHEN IsActiveMember IS NULL OR TRIM(IsActiveMember) = '' THEN 1 ELSE 0 END) AS Missing_ActiveMember,
    SUM(CASE WHEN Exited IS NULL OR TRIM(Exited) = '' THEN 1 ELSE 0 END) AS Missing_Exited
FROM clean_account_info;

SELECT Geography, COUNT(*) AS Total
FROM clean_customer_info
GROUP BY Geography;

SELECT Gender, COUNT(*) AS Total
FROM clean_customer_info
GROUP BY Gender;

SELECT HasCrCard, COUNT(*) AS Total
FROM clean_account_info
GROUP BY HasCrCard;

SELECT IsActiveMember, COUNT(*) AS Total
FROM clean_account_info
GROUP BY IsActiveMember;

-- 4. Data cleaning and standardization.
-- Keep unknown ages, salaries and credit scores as NULL.
-- Monetary cleanup assumes periods as decimal separators and commas
-- as thousands separators. Verify source formatting before executing.
-- Preserve decimal precision and negative signs for validation.

SET @previous_safe_updates = @@SESSION.sql_safe_updates;
SET SESSION sql_safe_updates = 0;

UPDATE clean_customer_info
SET CustomerId = NULLIF(TRIM(CustomerId), ''),
    Surname = COALESCE(NULLIF(TRIM(Surname), ''), 'Unknown'),
    CreditScore = NULLIF(TRIM(CreditScore), ''),
    Geography = CASE
        WHEN LOWER(TRIM(Geography)) IN ('fra', 'french', 'france') THEN 'France'
        WHEN LOWER(TRIM(Geography)) = 'germany' THEN 'Germany'
        WHEN LOWER(TRIM(Geography)) = 'spain' THEN 'Spain'
        ELSE NULLIF(TRIM(Geography), '')
    END,
    Gender = NULLIF(TRIM(Gender), ''),
    Age = NULLIF(TRIM(Age), ''),
    Tenure = NULLIF(TRIM(Tenure), ''),
    EstimatedSalary = NULLIF(
        REGEXP_REPLACE(TRIM(EstimatedSalary), '[,$€£[:space:]]', ''), ''
    );

UPDATE clean_account_info
SET CustomerId = NULLIF(TRIM(CustomerId), ''),
    Balance = NULLIF(
        REGEXP_REPLACE(TRIM(Balance), '[,$€£[:space:]]', ''), ''
    ),
    NumOfProducts = NULLIF(TRIM(NumOfProducts), ''),
    HasCrCard = CASE LOWER(TRIM(HasCrCard))
        WHEN 'yes' THEN '1'
        WHEN 'no' THEN '0'
        ELSE NULLIF(TRIM(HasCrCard), '')
    END,
    Tenure = NULLIF(TRIM(Tenure), ''),
    IsActiveMember = CASE LOWER(TRIM(IsActiveMember))
        WHEN 'yes' THEN '1'
        WHEN 'no' THEN '0'
        ELSE NULLIF(TRIM(IsActiveMember), '')
    END,
    Exited = NULLIF(TRIM(Exited), '');

SET SESSION sql_safe_updates = @previous_safe_updates;

-- 5. Pre-conversion validation.
-- Run this section separately. Required exception queries should
-- return zero rows before continuing to Section 6.

SELECT CustomerId, COUNT(*) AS Occurrences
FROM clean_customer_info
GROUP BY CustomerId
HAVING CustomerId IS NULL
    OR CustomerId NOT REGEXP '^[0-9]{1,20}$'
    OR COUNT(*) > 1;

SELECT CustomerId, COUNT(*) AS Occurrences
FROM clean_account_info
GROUP BY CustomerId
HAVING CustomerId IS NULL
    OR CustomerId NOT REGEXP '^[0-9]{1,20}$'
    OR COUNT(*) > 1;

SELECT CustomerId, Geography, Age, CreditScore, Tenure, EstimatedSalary
FROM clean_customer_info
WHERE Geography IS NULL OR Geography NOT IN ('France', 'Germany', 'Spain')
   OR Tenure IS NULL OR Tenure NOT REGEXP '^[0-9]{1,3}$'
   OR (Age IS NOT NULL AND Age NOT REGEXP '^[0-9]{1,3}$')
   OR (CreditScore IS NOT NULL AND CreditScore NOT REGEXP '^[0-9]{1,3}$')
   OR (EstimatedSalary IS NOT NULL
       AND EstimatedSalary NOT REGEXP '^[0-9]{1,10}([.][0-9]{1,2})?$')
   OR CHAR_LENGTH(Surname) > 100
   OR CHAR_LENGTH(Gender) > 20;

SELECT CustomerId, Balance, NumOfProducts, HasCrCard,
       Tenure, IsActiveMember, Exited
FROM clean_account_info
WHERE Balance IS NULL OR Balance NOT REGEXP '^[0-9]{1,13}([.][0-9]{1,2})?$'
   OR NumOfProducts IS NULL OR NumOfProducts NOT REGEXP '^[1-9][0-9]{0,2}$'
   OR Tenure IS NULL OR Tenure NOT REGEXP '^[0-9]{1,3}$'
   OR HasCrCard IS NULL OR HasCrCard NOT IN ('0', '1')
   OR IsActiveMember IS NULL OR IsActiveMember NOT IN ('0', '1')
   OR Exited IS NULL OR Exited NOT IN ('0', '1');

-- STOP: resolve all required exceptions before running Section 6.
-- Do not silently convert missing values into zero or delete
-- conflicting duplicate IDs without reviewing the source.

-- 6. Data type conversion and primary keys.
-- Use matching VARCHAR types in both tables for customer identifiers.

ALTER TABLE clean_customer_info
    MODIFY COLUMN CustomerId VARCHAR(20) NOT NULL,
    MODIFY COLUMN Surname VARCHAR(100),
    MODIFY COLUMN CreditScore INT NULL,
    MODIFY COLUMN Geography VARCHAR(50) NOT NULL,
    MODIFY COLUMN Gender VARCHAR(20) NULL,
    MODIFY COLUMN Age INT NULL,
    MODIFY COLUMN Tenure INT NOT NULL,
    MODIFY COLUMN EstimatedSalary DECIMAL(12,2) NULL,
    ADD PRIMARY KEY (CustomerId);

ALTER TABLE clean_account_info
    MODIFY COLUMN CustomerId VARCHAR(20) NOT NULL,
    MODIFY COLUMN Balance DECIMAL(15,2) NOT NULL,
    MODIFY COLUMN NumOfProducts INT NOT NULL,
    MODIFY COLUMN HasCrCard TINYINT NOT NULL,
    MODIFY COLUMN Tenure INT NOT NULL,
    MODIFY COLUMN IsActiveMember TINYINT NOT NULL,
    MODIFY COLUMN Exited TINYINT NOT NULL,
    ADD PRIMARY KEY (CustomerId);

DESCRIBE clean_customer_info;
DESCRIBE clean_account_info;

-- 7. Final data validation.

SELECT 'Customer Table' AS Table_Name,
       COUNT(*) AS Total_Records,
       COUNT(CustomerId) AS Non_Null_IDs,
       COUNT(DISTINCT CustomerId) AS Unique_IDs
FROM clean_customer_info
UNION ALL
SELECT 'Account Table', COUNT(*), COUNT(CustomerId), COUNT(DISTINCT CustomerId)
FROM clean_account_info;

SELECT CustomerId, COUNT(*) AS Occurrences
FROM clean_customer_info
GROUP BY CustomerId
HAVING COUNT(*) > 1;

SELECT CustomerId, COUNT(*) AS Occurrences
FROM clean_account_info
GROUP BY CustomerId
HAVING COUNT(*) > 1;

SELECT
    SUM(Surname = 'Unknown') AS Unknown_Surname,
    SUM(Age IS NULL) AS Missing_Age,
    SUM(CreditScore IS NULL) AS Missing_CreditScore,
    SUM(EstimatedSalary IS NULL) AS Missing_Salary
FROM clean_customer_info;

SELECT
    MIN(Age) AS Min_Age,
    MAX(Age) AS Max_Age,
    MIN(CreditScore) AS Min_CreditScore,
    MAX(CreditScore) AS Max_CreditScore,
    MIN(EstimatedSalary) AS Min_Salary,
    MAX(EstimatedSalary) AS Max_Salary
FROM clean_customer_info;

SELECT
    MIN(Balance) AS Min_Balance,
    MAX(Balance) AS Max_Balance,
    SUM(Balance IS NULL) AS Missing_Balance,
    SUM(Balance < 0) AS Negative_Balances
FROM clean_account_info;

-- Review unexpected ranges against the data dictionary.
SELECT CustomerId, Age, CreditScore, EstimatedSalary
FROM clean_customer_info
WHERE (Age IS NOT NULL AND (Age < 18 OR Age > 120))
   OR (CreditScore IS NOT NULL AND (CreditScore < 300 OR CreditScore > 850))
   OR EstimatedSalary < 0 OR Tenure < 0;

SELECT CustomerId, Balance, NumOfProducts, HasCrCard,
       Tenure, IsActiveMember, Exited
FROM clean_account_info
WHERE Balance IS NULL OR Balance < 0
   OR NumOfProducts < 1 OR Tenure < 0
   OR HasCrCard NOT IN (0, 1)
   OR IsActiveMember NOT IN (0, 1)
   OR Exited NOT IN (0, 1);

SELECT Geography, COUNT(*) AS Total_Customers
FROM clean_customer_info
GROUP BY Geography;

SELECT HasCrCard, COUNT(*) AS Total_Customers
FROM clean_account_info
GROUP BY HasCrCard;

SELECT IsActiveMember, COUNT(*) AS Total_Customers
FROM clean_account_info
GROUP BY IsActiveMember;

SELECT Exited, COUNT(*) AS Total_Customers
FROM clean_account_info
GROUP BY Exited;

-- 8. Data reconciliation across customer and account tables.
-- Confirm the intended one-to-one relationship by checking
-- unmatched IDs in both directions and shared tenure values.

SELECT c.CustomerId AS Customer_Without_Account
FROM clean_customer_info AS c
LEFT JOIN clean_account_info AS a ON c.CustomerId = a.CustomerId
WHERE a.CustomerId IS NULL;

SELECT a.CustomerId AS Account_Without_Customer
FROM clean_account_info AS a
LEFT JOIN clean_customer_info AS c ON a.CustomerId = c.CustomerId
WHERE c.CustomerId IS NULL;

SELECT c.CustomerId,
       c.Tenure AS Customer_Tenure,
       a.Tenure AS Account_Tenure
FROM clean_customer_info AS c
JOIN clean_account_info AS a ON c.CustomerId = a.CustomerId
WHERE NOT (c.Tenure <=> a.Tenure);

-- Reconciliation summary (verify against actual run).
SELECT
    (SELECT COUNT(*) FROM clean_customer_info) AS Customer_Records,
    (SELECT COUNT(*) FROM clean_account_info) AS Account_Records,
    (SELECT COUNT(*) FROM clean_customer_info c
        JOIN clean_account_info a ON c.CustomerId = a.CustomerId) AS Matched_Records,
    (SELECT COUNT(*) FROM clean_customer_info c
        LEFT JOIN clean_account_info a ON c.CustomerId = a.CustomerId
        WHERE a.CustomerId IS NULL) AS Unmatched_Customers,
    (SELECT COUNT(*) FROM clean_account_info a
        LEFT JOIN clean_customer_info c ON a.CustomerId = c.CustomerId
        WHERE c.CustomerId IS NULL) AS Unmatched_Accounts,
    (SELECT COUNT(*) FROM clean_customer_info c
        JOIN clean_account_info a ON c.CustomerId = a.CustomerId
        WHERE NOT (c.Tenure <=> a.Tenure)) AS Tenure_Mismatches;

-- END OF DATA CLEANING AND VALIDATION
-- Once all required checks have passed, run:
-- Bank_Churn_10_Business_Questions.sql
