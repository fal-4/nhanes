-- Total rows and age range check
SELECT 
    COUNT(*) AS total_rows,
    MIN(age) AS min_age,
    MAX(age) AS max_age
FROM nhanes_combined;

-- Depression prevalence (expect ~8-10%)
SELECT 
    ROUND(AVG(depression_bin)*100, 1) AS pct_depressed,
    COUNT(phq9_score) AS has_phq9
FROM nhanes_combined;

-- PHQ-9 score by income group
SELECT
    CASE 
        WHEN income_ratio < 1.0 THEN 'Below poverty'
        WHEN income_ratio < 2.0 THEN 'Near poverty'
        WHEN income_ratio < 4.0 THEN 'Middle income'
        ELSE 'Higher income'
    END AS income_group,
    COUNT(*) AS n,
    ROUND(AVG(phq9_score), 2) AS avg_phq9,
    ROUND(AVG(depression_bin)*100, 1) AS pct_depressed
FROM nhanes_combined
WHERE income_ratio IS NOT NULL
GROUP BY income_group;