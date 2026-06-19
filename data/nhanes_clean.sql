DROP VIEW IF EXISTS nhanes_combined;
CREATE VIEW nhanes_combined AS
    WITH phq9_cleaned AS (
        SELECT SEQN,
            CASE WHEN DPQ010 IN (7,9,'.') THEN NULL ELSE DPQ010 END AS q1,
            CASE WHEN DPQ020 IN (7,9,'.') THEN NULL ELSE DPQ020 END AS q2,
            CASE WHEN DPQ030 IN (7,9,'.') THEN NULL ELSE DPQ030 END AS q3,
            CASE WHEN DPQ040 IN (7,9,'.') THEN NULL ELSE DPQ040 END AS q4,
            CASE WHEN DPQ050 IN (7,9,'.') THEN NULL ELSE DPQ050 END AS q5,
            CASE WHEN DPQ060 IN (7,9,'.') THEN NULL ELSE DPQ060 END AS q6,
            CASE WHEN DPQ070 IN (7,9,'.') THEN NULL ELSE DPQ070 END AS q7,
            CASE WHEN DPQ080 IN (7,9,'.') THEN NULL ELSE DPQ080 END AS q8,
            CASE WHEN DPQ090 IN (7,9,'.') THEN NULL ELSE DPQ090 END AS q9
        FROM depression
    ),
    phq9_scored AS (
        SELECT SEQN,
            ROUND(q1 + q2 + q3 + q4 + q5 + q6 + q7 + q8 + q9) AS phq9_score
        FROM phq9_cleaned
    )
SELECT d.SEQN,
    d.RIAGENDR AS gender,
    d.RIDAGEYR AS age,
    CASE WHEN d.RIDRETH3 IN ('.') THEN NULL ELSE d.RIDRETH3 END AS race_ethnicity,
    CASE WHEN d.DMDCITZN IN (7,9,'.') THEN NULL ELSE d.DMDCITZN END AS citizenship,
    CASE WHEN d.DMDMARTL IN (77,99,'.') THEN NULL ELSE d.DMDMARTL END AS marital_status,
    CASE WHEN d.DMDEDUC2 IN (7,9,'.') THEN NULL ELSE d.DMDEDUC2 END AS education,
    CASE WHEN d.INDFMIN2 IN (77,99,'.') THEN NULL ELSE d.INDFMIN2 END AS fam_income,
    CASE WHEN d.INDFMPIR IN ('.') THEN NULL ELSE d.INDFMPIR END AS income_ratio,
    CASE WHEN d.RIDEXPRG IN ('.') THEN NULL ELSE d.RIDEXPRG END AS pregnancy,
    CASE WHEN bd.BMXBMI IN ('.') THEN NULL ELSE bd.BMXBMI END AS bmi,
    CASE WHEN bp.BPXPLS IN ('.') THEN NULL ELSE bp.BPXPLS END AS pulse,
    CASE WHEN bp.BPXPULS IN ('.') THEN NULL ELSE bp.BPXPULS END AS pulse_reg,
    ROUND((bp.BPXSY2 + bp.BPXSY3) / 2.0, 1) AS avg_systolic,
    ROUND((bp.BPXDI2 + bp.BPXDI3) / 2.0, 1) AS avg_diastolic,
    CASE WHEN di.DIQ010 IN (7,9,'.') THEN NULL ELSE di.DIQ010 END AS diab,
    CASE WHEN di.DIQ160 IN (7,9,'.') THEN NULL ELSE di.DIQ160 END AS prediabetes,
    CASE WHEN tc.LBXTC IN ('.') THEN NULL ELSE tc.LBXTC END AS total_cholmgdl,
    CASE WHEN hiq.HIQ011 IN (7,9,'.') THEN NULL ELSE hiq.HIQ011 END AS ins_status,
    CASE WHEN hiq.HIQ270 IN (7,9,'.') THEN NULL ELSE hiq.HIQ270 END AS prescr_cov,
    CASE WHEN fs.FSD032A IN (7,9,'.') THEN NULL ELSE fs.FSD032A END AS food_worry,
    CASE WHEN fs.FSD032B IN (7,9,'.') THEN NULL ELSE fs.FSD032B END AS food_notlast,
    CASE WHEN fs.FSD032C IN (7,9,'.') THEN NULL ELSE fs.FSD032C END AS balanced_food,
    p.phq9_score,
    CASE
        WHEN p.phq9_score IS NULL THEN NULL
        WHEN p.phq9_score >= 10   THEN 1
        ELSE 0
    END AS depression_bin,
    CASE
        WHEN p.phq9_score IS NULL            THEN NULL
        WHEN p.phq9_score BETWEEN 0  AND 4  THEN 'minimal'
        WHEN p.phq9_score BETWEEN 5  AND 9  THEN 'mild'
        WHEN p.phq9_score BETWEEN 10 AND 14 THEN 'moderate'
        WHEN p.phq9_score BETWEEN 15 AND 19 THEN 'moderately_severe'
        WHEN p.phq9_score BETWEEN 20 AND 27 THEN 'severe'
        ELSE NULL
    END AS depression_severity
FROM demographics d
LEFT JOIN body_measures bd ON d.SEQN = bd.SEQN
LEFT JOIN blood_pressure bp ON d.SEQN = bp.SEQN
LEFT JOIN diabetes di ON d.SEQN = di.SEQN
LEFT JOIN cholesterol tc ON d.SEQN = tc.SEQN
LEFT JOIN health_insurance hiq ON d.SEQN = hiq.SEQN
LEFT JOIN food_security fs ON d.SEQN = fs.SEQN
LEFT JOIN phq9_scored p ON d.SEQN = p.SEQN
WHERE d.RIDAGEYR BETWEEN 20 AND 79;