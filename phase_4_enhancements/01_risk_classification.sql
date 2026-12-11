-- ============================================================================
-- Script: phase_4_enhancements/01_risk_classification.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 4 Enhancements)
-- Description: Creates a new view (vw_student_risk_classification) without
--              modifying any existing tables or views. Classifies respondents
--              into Low, Medium, and High survey-indicator burden categories.
--
-- Classification Rules (Descriptive Survey Indicator Count, NOT Diagnosis):
--   indicator_burden_score = has_depression + has_anxiety + has_panic_attack
--     - 0 indicators -> 'Low'    (No self-reported indicators)
--     - 1 indicator  -> 'Medium' (Single self-reported indicator)
--     - 2-3          -> 'High'   (Multiple co-occurring indicators)
-- ============================================================================

USE student_mental_health_db;

CREATE OR REPLACE VIEW vw_student_risk_classification AS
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
    (m.has_depression + m.has_anxiety + m.has_panic_attack) AS indicator_burden_score,
    CASE
        WHEN (m.has_depression + m.has_anxiety + m.has_panic_attack) = 0 THEN 'Low'
        WHEN (m.has_depression + m.has_anxiety + m.has_panic_attack) = 1 THEN 'Medium'
        ELSE 'High'
    END AS risk_category
FROM students s
INNER JOIN courses c ON s.course_id = c.course_id
INNER JOIN cgpa_bands b ON s.cgpa_band_id = b.cgpa_band_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id;

-- Verify distribution across risk categories (Expected total: 101)
SELECT
    risk_category,
    COUNT(*) AS student_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_students,
    SUM(sought_specialist_treatment) AS sought_treatment_count
FROM vw_student_risk_classification
GROUP BY risk_category
ORDER BY FIELD(risk_category, 'Low', 'Medium', 'High');
