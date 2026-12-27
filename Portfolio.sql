CREATE DATABASE  IF NOT EXISTS sba_project3;
use SBA_project3;
-- Portfolio Overview
-- 1. What is the total number of loans?
SELECT 
    loan_status,
    COUNT(*) AS loan_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_portfolio
FROM loans
GROUP BY loan_status
ORDER BY loan_count DESC;

SELECT COUNT(*) AS total_loans
FROM loans;


-- 2. What is the total approved loan amount?
-- How much loan value was approved across the portfolio?
select
round(sum(gross_approval),2) as total_approved_amount
from loans;
-- 3. What is the total funded loan amount?
select
round(sum(gross_approval),2) as funded_loans_approved_value
from loans
where is_funded=1;
-- 4. What is the average loan amount?
select round(avg(gross_approval),2) as average_approved_loan_amount
from loans
WHERE is_funded = 1;
-- 5. What is the average interest rate?
select round(avg(interest_rate),2)As average_interest_rate
from loans
WHERE is_funded = 1;
-- 6. What is the average loan term in months?
select round(avg(term_months),2) As average_loan_term
from loans
WHERE is_funded = 1;

-- 8. What percentage of funded loans are fully paid?
SELECT 
    COUNT(*) AS funded_loans,
    SUM(CASE WHEN loan_status = 'PIF' THEN 1 ELSE 0 END) AS paid_in_full_loans,
    ROUND(
        100.0 * SUM(CASE WHEN loan_status = 'PIF' THEN 1 ELSE 0 END) / COUNT(*), 
        2
    ) AS pct_fully_paid
FROM loans
WHERE is_funded = 1;

-- 9. What percentage of funded loans are charged off?
SELECT 
    COUNT(*) AS funded_loans,
    SUM(CASE WHEN loan_status = 'CHGOFF' THEN 1 ELSE 0 END) AS charged_off_loans,
    ROUND(
        100.0 * SUM(CASE WHEN loan_status = 'CHGOFF' THEN 1 ELSE 0 END) / COUNT(*), 
        2
    ) AS pct_charged_off
FROM loans
WHERE is_funded = 1;

-- 10. What is the unguaranteed exposure and percentage of the funded portfolio?
SELECT
    ROUND(SUM(unguaranteed_amount), 2) AS funded_original_unguaranteed_approval,
    ROUND(
        SUM(unguaranteed_amount) * 100.0 / NULLIF(SUM(gross_approval), 0),
        2
    ) AS unguaranteed_pct
FROM loans
WHERE is_funded = 1;

-- 11. How does unguaranteed exposure compare by loan status?
SELECT
    loan_status,
    ROUND(SUM(gross_approval), 2) AS total_amount,
    ROUND(SUM(unguaranteed_amount), 2) AS original_unguaranteed_approval,
    ROUND(
        SUM(unguaranteed_amount) * 100.0 / NULLIF(SUM(gross_approval), 0),
        2
    ) AS unguaranteed_pct
FROM loans
WHERE is_funded = 1
GROUP BY loan_status
ORDER BY original_unguaranteed_approval DESC;
