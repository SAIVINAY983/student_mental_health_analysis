-- ============================================================================
-- Script: 11_views.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Creates reusable analytical views for reporting and BI/SQL
--              consumption without duplicating join logic.
-- ============================================================================

USE student_mental_health_db;

-- 1. Denormalized Analytical View: Complete Student & Mental Health Profile
CREATE OR REPLACE VIEW vw_student_mental_health_profile AS
SELECT
    s.student_id,
    s.survey_timestamp,
    s.gender,
    s.age,
    CASE WHEN s.marital_status = 1 THEN 'Married' ELSE 'Single' END AS marital_status,
    c.course_name,
    c.discipline_group,
    s.study_year,
    b.cgpa_range,
    b.band_order,
    m.has_depression,
    m.has_anxiety,
    m.has_panic_attack,
    m.sought_specialist_treatment,
    (m.has_depression + m.has_anxiety + m.has_panic_attack) AS total_indicators_reported
FROM students s
INNER JOIN courses c ON s.course_id = c.course_id
INNER JOIN cgpa_bands b ON s.cgpa_band_id = b.cgpa_band_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id;

-- 2. Summary View: Mental Health Prevalence by Discipline Group
CREATE OR REPLACE VIEW vw_discipline_summary AS
SELECT
    c.discipline_group,
    COUNT(*) AS student_count,
    SUM(m.has_depression) AS depression_count,
    ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depression_pct,
    SUM(m.has_anxiety) AS anxiety_count,
    ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxiety_pct,
    SUM(m.has_panic_attack) AS panic_attack_count,
    ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(*), 2) AS panic_attack_pct,
    SUM(m.sought_specialist_treatment) AS specialist_treatment_count
FROM students s
INNER JOIN courses c ON s.course_id = c.course_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY c.discipline_group;

-- 3. Summary View: Mental Health Prevalence by CGPA Band
CREATE OR REPLACE VIEW vw_cgpa_mental_health_summary AS
SELECT
    b.band_order,
    b.cgpa_range,
    COUNT(s.student_id) AS student_count,
    SUM(m.has_depression) AS depression_count,
    ROUND(100.0 * SUM(m.has_depression) / COUNT(s.student_id), 2) AS depression_pct,
    SUM(m.has_anxiety) AS anxiety_count,
    ROUND(100.0 * SUM(m.has_anxiety) / COUNT(s.student_id), 2) AS anxiety_pct,
    SUM(m.has_panic_attack) AS panic_attack_count,
    ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(s.student_id), 2) AS panic_attack_pct,
    SUM(m.sought_specialist_treatment) AS specialist_treatment_count
FROM cgpa_bands b
INNER JOIN students s ON b.cgpa_band_id = s.cgpa_band_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY b.cgpa_band_id, b.band_order, b.cgpa_range
ORDER BY b.band_order ASC;

-- Verify views
SELECT * FROM vw_cgpa_mental_health_summary;
SELECT * FROM vw_discipline_summary ORDER BY student_count DESC;
