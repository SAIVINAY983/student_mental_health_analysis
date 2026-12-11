-- ============================================================================
-- Script: 09_cte_analysis.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Advanced analytical queries using Common Table Expressions
--              (CTEs) and conditional aggregation to examine co-occurrence,
--              treatment-seeking gaps, and demographic/academic patterns.
-- ============================================================================

USE student_mental_health_db;

-- 1. Multi-Indicator Co-Occurrence & Treatment Gap Analysis
WITH student_indicators AS (
    SELECT
        s.student_id,
        s.gender,
        s.study_year,
        b.cgpa_range,
        b.band_order,
        m.has_depression,
        m.has_anxiety,
        m.has_panic_attack,
        m.sought_specialist_treatment,
        (m.has_depression + m.has_anxiety + m.has_panic_attack) AS indicator_count
    FROM students s
    INNER JOIN cgpa_bands b ON s.cgpa_band_id = b.cgpa_band_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
)
SELECT
    CASE
        WHEN indicator_count = 0 THEN '0 - None Reported'
        WHEN indicator_count = 1 THEN '1 - Single Indicator'
        WHEN indicator_count = 2 THEN '2 - Dual Indicators'
        ELSE '3 - All Three Indicators'
    END AS indicator_profile,
    COUNT(*) AS student_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_students,
    SUM(sought_specialist_treatment) AS sought_treatment_count,
    ROUND(100.0 * SUM(sought_specialist_treatment) / COUNT(*), 2) AS treatment_rate_pct
FROM student_indicators
GROUP BY indicator_profile
ORDER BY indicator_profile ASC;

-- 2. Exact Co-Occurrence Combination Matrix (Depression / Anxiety / Panic)
WITH combinations AS (
    SELECT
        has_depression,
        has_anxiety,
        has_panic_attack,
        COUNT(*) AS student_count,
        SUM(sought_specialist_treatment) AS treated_count
    FROM mental_health_responses
    GROUP BY has_depression, has_anxiety, has_panic_attack
)
SELECT
    CASE WHEN has_depression = 1 THEN 'Yes' ELSE 'No' END AS depression,
    CASE WHEN has_anxiety = 1 THEN 'Yes' ELSE 'No' END AS anxiety,
    CASE WHEN has_panic_attack = 1 THEN 'Yes' ELSE 'No' END AS panic_attack,
    student_count,
    ROUND(100.0 * student_count / SUM(student_count) OVER (), 2) AS pct_of_total,
    treated_count
FROM combinations
ORDER BY student_count DESC;

-- 3. Chained CTE: Discipline Group Risk Comparison vs Survey Baseline
WITH baseline AS (
    SELECT
        AVG(has_depression) AS avg_dep,
        AVG(has_anxiety) AS avg_anx,
        AVG(has_panic_attack) AS avg_pan
    FROM mental_health_responses
),
discipline_stats AS (
    SELECT
        c.discipline_group,
        COUNT(*) AS total_students,
        AVG(m.has_depression) AS dep_rate,
        AVG(m.has_anxiety) AS anx_rate,
        AVG(m.has_panic_attack) AS pan_rate,
        SUM(CASE WHEN (m.has_depression + m.has_anxiety + m.has_panic_attack) > 0 THEN 1 ELSE 0 END) AS any_indicator_students
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    GROUP BY c.discipline_group
)
SELECT
    d.discipline_group,
    d.total_students,
    ROUND(100.0 * d.dep_rate, 2) AS depression_pct,
    ROUND(100.0 * (d.dep_rate - b.avg_dep), 2) AS dep_diff_vs_avg_pp,
    ROUND(100.0 * d.anx_rate, 2) AS anxiety_pct,
    ROUND(100.0 * d.pan_rate, 2) AS panic_pct,
    ROUND(100.0 * d.any_indicator_students / d.total_students, 2) AS any_indicator_pct
FROM discipline_stats d
CROSS JOIN baseline b
ORDER BY d.total_students DESC, depression_pct DESC;

-- 4. Conditional Aggregation: Gender x Marital Status Cross-Tabulation
WITH demographic_cross AS (
    SELECT
        s.gender,
        CASE WHEN s.marital_status = 1 THEN 'Married' ELSE 'Single' END AS marital_status,
        m.has_depression,
        m.has_anxiety,
        m.has_panic_attack,
        m.sought_specialist_treatment
    FROM students s
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
)
SELECT
    gender,
    marital_status,
    COUNT(*) AS student_count,
    SUM(has_depression) AS depression_yes,
    ROUND(100.0 * SUM(has_depression) / COUNT(*), 2) AS depression_pct,
    SUM(has_anxiety) AS anxiety_yes,
    ROUND(100.0 * SUM(has_anxiety) / COUNT(*), 2) AS anxiety_pct,
    SUM(has_panic_attack) AS panic_yes,
    ROUND(100.0 * SUM(has_panic_attack) / COUNT(*), 2) AS panic_pct,
    SUM(sought_specialist_treatment) AS specialist_yes
FROM demographic_cross
GROUP BY gender, marital_status
ORDER BY gender ASC, marital_status ASC;
