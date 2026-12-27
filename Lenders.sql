-- Business Group & Lender Performance Analysis
-- 1. What is the distribution of loans by business group?
SELECT
    business_age_group,
    COUNT(*) AS loan_count,
    ROUND(COUNT(*) * 100.0 / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS pct_of_portfolio
FROM loans
WHERE is_funded = 1
GROUP BY business_age_group
ORDER BY loan_count DESC;
-- 2. Which business group has the highest loan amount?
SELECT
    business_age_group,
    COUNT(*) AS loan_count,
    ROUND(SUM(gross_approval), 2) AS total_approved_amount,
    ROUND(
        SUM(gross_approval) * 100.0 / NULLIF(SUM(SUM(gross_approval)) OVER (), 0),
        2
    ) AS pct_of_total_amount
FROM loans
WHERE is_funded = 1
GROUP BY business_age_group
ORDER BY total_approved_amount DESC
LIMIT 1;

-- 3. Which lenders have issued the highest number of loans?
SELECT
    COALESCE(
        CONCAT('FDIC-', bank_fdic_number),
        CONCAT('NCUA-', bank_ncua_number),
        CONCAT('NAME-', bank_name)
    ) AS lender_id,
    MAX(bank_name) AS bank_name,
    COUNT(*) AS total_loans,
   --  SUM(CASE WHEN is_funded = 1 THEN 1 ELSE 0 END) AS funded_loans,
    ROUND(SUM(gross_approval), 2) AS total_approved_amount
FROM loans
WHERE is_funded = 1
GROUP BY lender_id
ORDER BY total_loans DESC
LIMIT 10;

-- 4. Which lenders have the highest funded loan amounts?
SELECT
    COALESCE(
        CONCAT('FDIC-', bank_fdic_number),
        CONCAT('NCUA-', bank_ncua_number),
        CONCAT('NAME-', bank_name)
    ) AS lender_id,
    MAX(bank_name) AS bank_name,
    COUNT(*) AS funded_loans,
    ROUND(SUM(gross_approval), 2) AS total_funded_amount,
    ROUND(
        SUM(gross_approval) * 100.0 / NULLIF(SUM(SUM(gross_approval)) OVER (), 0),
        2
    ) AS pct_of_funded_amount
FROM loans
WHERE is_funded = 1
GROUP BY lender_id
ORDER BY total_funded_amount DESC
LIMIT 3;

-- 5. Which lenders have the highest charge-off rates?
SELECT
  COALESCE(CONCAT('FDIC-', bank_fdic_number),
           CONCAT('NCUA-', bank_ncua_number),
           CONCAT('NAME-', bank_name)) AS lender_id,
  MAX(bank_name) AS bank_name,
  COUNT(*) AS funded_loans,
  SUM(chargeoff_5y) AS charged_off_5y,
  ROUND(100.0 * AVG(chargeoff_5y), 2) AS co_rate_5y_pct
FROM loans
WHERE is_funded = 1
GROUP BY lender_id
HAVING COUNT(*) >= 500
ORDER BY co_rate_5y_pct DESC
LIMIT 5;
-- 6. Which lenders have the highest total charge-off amounts?
SELECT
    COALESCE(
        CONCAT('FDIC-', bank_fdic_number),
        CONCAT('NCUA-', bank_ncua_number),
        CONCAT('NAME-', bank_name)
    ) AS lender_id,
    MAX(bank_name) AS bank_name,
    COUNT(*) AS charged_off_loans,
    ROUND(SUM(chargeoff_amount), 2) AS gross_charge_off
FROM loans
WHERE loan_status = 'CHGOFF'
GROUP BY lender_id
ORDER BY gross_charge_off DESC
LIMIT 5;

-- 7. How does each lender's actual charge-off rate compare with its peer-expected charge-off rate?
-- 8. Which lenders perform better or worse than expected?
WITH base_loans AS (
    SELECT
        COALESCE(
            CONCAT('FDIC-', bank_fdic_number),
            CONCAT('NCUA-', bank_ncua_number),
            CONCAT('NAME-', bank_name)
        ) AS lender_id,
        bank_name,
        sector,
        size_band,
        approval_fy,
        processing_method,
        loan_status
    FROM loans
    WHERE is_funded = 1
),
segment_totals AS (
    SELECT
        sector,
        size_band,
        approval_fy,
        processing_method,
        COUNT(*) AS seg_loans,
        SUM(CASE WHEN loan_status = 'CHGOFF' THEN 1 ELSE 0 END) AS seg_chargeoffs
    FROM base_loans
    GROUP BY sector, size_band, approval_fy, processing_method
),
lender_segment AS (
    SELECT
        b.lender_id,
        MAX(b.bank_name) AS bank_name,
        b.sector,
        b.size_band,
        b.approval_fy,
        b.processing_method,
        COUNT(*) AS lender_seg_loans,
        SUM(CASE WHEN b.loan_status = 'CHGOFF' THEN 1 ELSE 0 END) AS lender_seg_chargeoffs,
        st.seg_loans,
        st.seg_chargeoffs
    FROM base_loans b
    JOIN segment_totals st
        ON b.sector = st.sector
       AND b.size_band = st.size_band
       AND b.approval_fy = st.approval_fy
       AND b.processing_method = st.processing_method
    GROUP BY
        b.lender_id,
        b.sector,
        b.size_band,
        b.approval_fy,
        b.processing_method,
        st.seg_loans,
        st.seg_chargeoffs
),
peer_expected AS (
    SELECT
        lender_id,
        MAX(bank_name) AS bank_name,
        SUM(lender_seg_loans) AS funded_loans,
        SUM(lender_seg_chargeoffs) AS actual_chargeoffs,
        SUM(
            lender_seg_loans * (
                (seg_chargeoffs - lender_seg_chargeoffs) * 1.0
                / NULLIF(seg_loans - lender_seg_loans, 0)
            )
        ) AS expected_chargeoffs
    FROM lender_segment
    WHERE (seg_loans - lender_seg_loans) > 0
    GROUP BY lender_id
    HAVING SUM(lender_seg_loans) >= 500
)
SELECT
    lender_id,
    bank_name,
    funded_loans,
    actual_chargeoffs,
    ROUND(expected_chargeoffs, 2) AS expected_chargeoffs,
    ROUND(100.0 * actual_chargeoffs / NULLIF(funded_loans, 0), 2) AS actual_rate_pct,
    ROUND(100.0 * expected_chargeoffs / NULLIF(funded_loans, 0), 2) AS peer_expected_rate_pct,
    ROUND(
        (100.0 * actual_chargeoffs / NULLIF(funded_loans, 0))
        - (100.0 * expected_chargeoffs / NULLIF(funded_loans, 0)),
        2
    ) AS variance_pct_pts,
    ROUND(actual_chargeoffs / NULLIF(expected_chargeoffs, 0), 2) AS ae_ratio,
    CASE
        WHEN actual_chargeoffs > 1.2 * expected_chargeoffs THEN 'Worse'
        WHEN actual_chargeoffs < 0.8 * expected_chargeoffs THEN 'Better'
        ELSE 'Near expected'
    END AS performance_status
FROM peer_expected
ORDER BY ae_ratio DESC;
