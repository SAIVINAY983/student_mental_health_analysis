-- ============================================================================
-- Script: 06_aggregate_analysis.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Intermediate aggregate analysis using GROUP BY, HAVING,
--              aggregate functions, and CASE expressions.
-- ============================================================================

USE student_mental_health_db;

-- 1. Overall prevalence of self-reported mental health indicators & treatment
SELECT
    COUNT(*) AS total_students,
    SUM(has_depression) AS depression_count,
    ROUND(100.0 * SUM(has_depression) / COUNT(*), 2) AS depression_pct,
    SUM(has_anxiety) AS anxiety_count,
    ROUND(100.0 * SUM(has_anxiety) / COUNT(*), 2) AS anxiety_pct,
    SUM(has_panic_attack) AS panic_attack_count,
    ROUND(100.0 * SUM(has_panic_attack) / COUNT(*), 2) AS panic_attack_pct,
    SUM(CASE WHEN has_depression = 1 OR has_anxiety = 1 OR has_panic_attack = 1 THEN 1 ELSE 0 END) AS any_indicator_count,
    ROUND(100.0 * SUM(CASE WHEN has_depression = 1 OR has_anxiety = 1 OR has_panic_attack = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS any_indicator_pct,
    SUM(sought_specialist_treatment) AS specialist_treatment_count,
    ROUND(100.0 * SUM(sought_specialist_treatment) / COUNT(*), 2) AS specialist_treatment_pct
FROM mental_health_responses;

-- 2. Mental health indicators by gender
SELECT
    s.gender,
    COUNT(*) AS student_count,
    SUM(m.has_depression) AS depression_count,
    ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depression_pct,
    SUM(m.has_anxiety) AS anxiety_count,
    ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxiety_pct,
    SUM(m.has_panic_attack) AS panic_attack_count,
    ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panic_attack_pct
FROM students s
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY s.gender
ORDER BY student_count DESC;

-- 3. Mental health indicators across age groups using CASE
SELECT
    CASE
        WHEN s.age IS NULL THEN 'Unknown'
        WHEN s.age BETWEEN 18 AND 19 THEN '18-19'
        WHEN s.age BETWEEN 20 AND 21 THEN '20-21'
        ELSE '22-24'
    END AS age_group,
    COUNT(*) AS student_count,
    SUM(m.has_depression) AS depression_count,
    ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depression_pct,
    SUM(m.has_anxiety) AS anxiety_count,
    ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxiety_pct,
    SUM(m.has_panic_attack) AS panic_attack_count,
    ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panic_attack_pct
FROM students s
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY age_group
ORDER BY age_group ASC;

-- 4. Mental health indicators by year of study (MIN/MAX/AVG automatically ignore NULL ages)
SELECT
    s.study_year,
    COUNT(*) AS student_count,
    MIN(s.age) AS min_age,
    MAX(s.age) AS max_age,
    ROUND(AVG(s.age), 2) AS avg_age,
    SUM(m.has_depression) AS depression_count,
    ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depression_pct,
    SUM(m.has_anxiety) AS anxiety_count,
    ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxiety_pct,
    SUM(m.has_panic_attack) AS panic_attack_count,
    ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panic_attack_pct
FROM students s
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY s.study_year
ORDER BY s.study_year ASC;

-- 5. Mental health indicators by marital status
SELECT
    CASE WHEN s.marital_status = 1 THEN 'Married' ELSE 'Single' END AS marital_status_label,
    COUNT(*) AS student_count,
    SUM(m.has_depression) AS depression_count,
    ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depression_pct,
    SUM(m.has_anxiety) AS anxiety_count,
    ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxiety_pct,
    SUM(m.has_panic_attack) AS panic_attack_count,
    ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panic_attack_pct
FROM students s
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY s.marital_status
ORDER BY student_count DESC;

-- 6. Discipline groups with at least 5 respondents (GROUP BY + HAVING)
SELECT
    c.discipline_group,
    COUNT(*) AS student_count,
    SUM(m.has_depression) AS depression_count,
    ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depression_pct,
    SUM(m.has_anxiety) AS anxiety_count,
    ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxiety_pct
FROM students s
INNER JOIN courses c ON s.course_id = c.course_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY c.discipline_group
HAVING COUNT(*) >= 5
ORDER BY depression_pct DESC, student_count DESC;
