-- Loan Default & Financial Risk Analysis

-- 2. What is the total charge-off amount?
select COUNT(*) AS total_charged_off_loans, 
ROUND(SUM(chargeoff_amount), 2) AS gross_charge_off

from loans
where is_chargeoff=1;
-- 3. What is the average loan amount of charged-off loans?
SELECT
    ROUND(AVG(gross_approval), 2) AS avg_charged_off_loan_amount
FROM loans
WHERE is_chargeoff = 1;

-- 4. Which loan-size category has the highest 5-year charge-off rate?
SELECT
    size_band,
    COUNT(*) AS funded_loans,
    COUNT(chargeoff_5y) AS eligible_5y_loans,
    SUM(chargeoff_5y) AS charged_off_5y,
    ROUND(100.0 * AVG(chargeoff_5y), 2) AS co_rate_5y_pct
FROM loans
WHERE is_funded = 1
GROUP BY size_band
ORDER BY co_rate_5y_pct DESC;

-- 5. Which loan-size category has the highest total charge-off amount?
SELECT
    size_band,
    COUNT(*) AS charged_off_loans,
    ROUND(SUM(chargeoff_amount), 2) AS gross_charge_off
FROM loans
WHERE loan_status = 'CHGOFF'
GROUP BY size_band
ORDER BY gross_charge_off DESC
;
-- 6. Which state has the highest number of loans?
SELECT
    project_state,
    COUNT(*) AS total_loans
FROM loans
GROUP BY project_state
ORDER BY total_loans DESC
;


-- 7. Which state has the highest number of charged-off loans?
SELECT 
    project_state,
    COUNT(*) AS charged_off_loans
FROM loans
WHERE loan_status = 'CHGOFF'
GROUP BY project_state
ORDER BY charged_off_loans DESC
;

-- 8. Which state has the highest 5-year charge-off rate?
SELECT
    project_state,
    COUNT(*) AS funded_loans,
    COUNT(chargeoff_5y) AS eligible_5y_loans,
    SUM(chargeoff_5y) AS charged_off_5y,
    ROUND(100.0 * AVG(chargeoff_5y), 2) AS co_rate_5y_pct
FROM loans
WHERE is_funded = 1
GROUP BY project_state
HAVING COUNT(*) >= 500
ORDER BY co_rate_5y_pct DESC, charged_off_5y DESC
;


-- 9. Which industry has the highest number of loans?
SELECT
    sector,
    COUNT(*) AS total_loans
FROM loans
GROUP BY sector
ORDER BY total_loans DESC
;

-- 10. Which industry has the highest number of charged-off loans?
SELECT 
    sector,
    COUNT(*) AS charged_off_loans
FROM loans
WHERE loan_status = 'CHGOFF'
GROUP BY sector
ORDER BY charged_off_loans DESC
;
-- 11. Which industry has the highest 5-year charge-off rate?
SELECT
    sector,
    COUNT(*) AS funded_loans,
    COUNT(chargeoff_5y) AS eligible_5y_loans,
    SUM(chargeoff_5y) AS charged_off_5y,
    ROUND(100.0 * AVG(chargeoff_5y), 2) AS co_rate_5y_pct
FROM loans
WHERE is_funded = 1
GROUP BY sector
HAVING COUNT(*) >= 500
ORDER BY co_rate_5y_pct DESC, charged_off_5y DESC
;
-- 12. Which industry has the highest total charge-off amount?
SELECT 
    sector,
    round(sum(chargeoff_amount),2) AS gross_charge_off
FROM loans
WHERE loan_status = 'CHGOFF'
GROUP BY sector
ORDER BY gross_charge_off DESC
;
-- 13. Which industry and loan-size combination has the highest 5-year charge-off rate?
SELECT
    sector,
    size_band,
    COUNT(*) AS funded_loans,
    COUNT(chargeoff_5y) AS eligible_5y_loans,
    SUM(chargeoff_5y) AS charged_off_5y,
    ROUND(100.0 * AVG(chargeoff_5y), 2) AS co_rate_5y_pct
FROM loans
WHERE is_funded = 1
GROUP BY sector, size_band
HAVING COUNT(*) >= 500
ORDER BY co_rate_5y_pct DESC, charged_off_5y DESC
;

-- 14. How does the 5-year charge-off rate vary across approval years?
SELECT
    approval_fy,
    COUNT(chargeoff_5y) AS eligible_5y_loans,
    ROUND(100.0 * AVG(chargeoff_5y), 2) AS co_rate_5y_pct
FROM loans
WHERE is_funded = 1
GROUP BY approval_fy
ORDER BY approval_fy ASC;

-- 15. Loss concentration by industry (gross charge-offs)
WITH s AS (
    SELECT
        sector,
        ROUND(SUM(chargeoff_amount), 2) AS gross_chargeoff_loss
    FROM loans
    WHERE is_chargeoff = 1
    GROUP BY sector
)
SELECT
    sector,
    gross_chargeoff_loss,
    ROUND(100.0 * gross_chargeoff_loss / NULLIF(SUM(gross_chargeoff_loss) OVER (), 0), 2) AS pct_of_loss,
    ROUND(
        100.0 * SUM(gross_chargeoff_loss) OVER (ORDER BY gross_chargeoff_loss DESC)
        / NULLIF(SUM(gross_chargeoff_loss) OVER (), 0),
        2
    ) AS cumulative_pct
FROM s
ORDER BY gross_chargeoff_loss DESC;

