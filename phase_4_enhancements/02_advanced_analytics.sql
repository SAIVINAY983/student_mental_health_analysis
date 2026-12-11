-- ============================================================================
-- Script: phase_4_enhancements/02_advanced_analytics.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 4 Enhancements)
-- Description: Advanced analytical reports grounded strictly in existing
--              student_mental_health_db columns.
-- Note: Sleep duration and study hours are NOT present in original_dataset.csv
--       and are therefore not fabricated; study_year and age are analyzed.
-- ============================================================================

USE student_mental_health_db;

-- 1. Top 10 students by survey-indicator burden score (0-3)
SELECT
    v.student_id,
    v.gender,
    v.age,
    v.course_name,
    v.study_year,
    v.cgpa_range,
    v.indicator_burden_score,
    v.risk_category,
    v.sought_specialist_treatment
FROM vw_student_risk_classification v
ORDER BY
    v.indicator_burden_score DESC,
    v.sought_specialist_treatment DESC,
    v.student_id ASC
LIMIT 10;

-- 2. Average indicator burden score by course (courses with >= 2 respondents)
SELECT
    c.course_name,
    c.discipline_group,
    COUNT(*) AS student_count,
    ROUND(AVG(m.has_depression + m.has_anxiety + m.has_panic_attack), 2) AS avg_burden_score,
    SUM(m.has_depression) AS depression_count,
    SUM(m.has_anxiety) AS anxiety_count,
    SUM(m.has_panic_attack) AS panic_attack_count
FROM students s
INNER JOIN courses c ON s.course_id = c.course_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY c.course_id, c.course_name, c.discipline_group
HAVING COUNT(*) >= 2
ORDER BY avg_burden_score DESC, student_count DESC, c.course_name ASC;

-- 3. CGPA band versus mental health indicators and average burden score
SELECT
    b.cgpa_range,
    COUNT(s.student_id) AS student_count,
    ROUND(AVG(m.has_depression + m.has_anxiety + m.has_panic_attack), 2) AS avg_burden_score,
    ROUND(100.0 * SUM(m.has_depression) / COUNT(s.student_id), 2) AS depression_pct,
    ROUND(100.0 * SUM(m.has_anxiety) / COUNT(s.student_id), 2) AS anxiety_pct,
    ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(s.student_id), 2) AS panic_attack_pct
FROM cgpa_bands b
INNER JOIN students s ON b.cgpa_band_id = s.cgpa_band_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY b.cgpa_band_id, b.cgpa_range, b.band_order
ORDER BY b.band_order ASC;

-- 4. Course-wise mental health & risk category distribution (CTE + HAVING)
WITH course_risk AS (
    SELECT
        course_name,
        discipline_group,
        COUNT(*) AS student_count,
        SUM(CASE WHEN risk_category = 'Low' THEN 1 ELSE 0 END) AS low_risk_count,
        SUM(CASE WHEN risk_category = 'Medium' THEN 1 ELSE 0 END) AS medium_risk_count,
        SUM(CASE WHEN risk_category = 'High' THEN 1 ELSE 0 END) AS high_risk_count
    FROM vw_student_risk_classification
    GROUP BY course_name, discipline_group
    HAVING COUNT(*) >= 2
)
SELECT
    course_name,
    discipline_group,
    student_count,
    low_risk_count,
    medium_risk_count,
    high_risk_count,
    ROUND(100.0 * high_risk_count / student_count, 2) AS high_risk_pct
FROM course_risk
ORDER BY high_risk_pct DESC, student_count DESC;

-- 5. Student count and treatment-seeking breakdown by risk category
SELECT
    risk_category,
    COUNT(*) AS student_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM students), 2) AS pct_of_total,
    SUM(sought_specialist_treatment) AS treated_count,
    ROUND(100.0 * SUM(sought_specialist_treatment) / COUNT(*), 2) AS treatment_rate_pct
FROM vw_student_risk_classification
GROUP BY risk_category
ORDER BY FIELD(risk_category, 'Low', 'Medium', 'High');

-- 6. Study year & age group versus indicator burden (available survey fields)
SELECT
    study_year,
    COUNT(*) AS student_count,
    MIN(age) AS min_age,
    MAX(age) AS max_age,
    ROUND(AVG(age), 2) AS avg_age,
    ROUND(AVG(indicator_burden_score), 2) AS avg_burden_score,
    SUM(CASE WHEN risk_category = 'High' THEN 1 ELSE 0 END) AS high_risk_count
FROM vw_student_risk_classification
GROUP BY study_year
ORDER BY study_year ASC;
