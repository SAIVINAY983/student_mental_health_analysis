-- ============================================================================
-- Script: phase_4_enhancements/05_stored_procedures.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 4 Enhancements)
-- Description: Checks existing stored procedures for name conflicts and
--              creates 3 new reusable stored procedures for course-wise,
--              risk-category, and CGPA-band analysis.
-- ============================================================================

USE student_mental_health_db;

-- 1. Check existing routines in student_mental_health_db
SELECT ROUTINE_NAME, ROUTINE_TYPE
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA = 'student_mental_health_db'
ORDER BY ROUTINE_NAME;

-- Drop only the new Phase 4 procedures if re-running this script
DROP PROCEDURE IF EXISTS sp_course_mental_health_summary;
DROP PROCEDURE IF EXISTS sp_risk_category_summary;
DROP PROCEDURE IF EXISTS sp_cgpa_band_analysis;

DELIMITER //

-- 2. Course-wise mental health summary filtered by discipline group (or NULL for all)
CREATE PROCEDURE sp_course_mental_health_summary(IN p_discipline_group VARCHAR(60))
BEGIN
    SELECT
        course_name,
        discipline_group,
        COUNT(*) AS student_count,
        ROUND(AVG(indicator_burden_score), 2) AS avg_burden_score,
        SUM(has_depression) AS depression_count,
        SUM(has_anxiety) AS anxiety_count,
        SUM(has_panic_attack) AS panic_attack_count,
        SUM(CASE WHEN risk_category = 'High' THEN 1 ELSE 0 END) AS high_risk_count
    FROM vw_student_risk_classification
    WHERE p_discipline_group IS NULL
       OR p_discipline_group = ''
       OR discipline_group = p_discipline_group
    GROUP BY course_name, discipline_group
    ORDER BY student_count DESC, avg_burden_score DESC, course_name ASC;
END //

-- 3. Risk-category summary filtered by risk_category ('Low', 'Medium', 'High', or NULL for all)
CREATE PROCEDURE sp_risk_category_summary(IN p_risk_category VARCHAR(10))
BEGIN
    SELECT
        risk_category,
        gender,
        COUNT(*) AS student_count,
        ROUND(AVG(age), 2) AS avg_age,
        SUM(sought_specialist_treatment) AS sought_treatment_count,
        ROUND(100.0 * SUM(sought_specialist_treatment) / COUNT(*), 2) AS treatment_rate_pct
    FROM vw_student_risk_classification
    WHERE p_risk_category IS NULL
       OR p_risk_category = ''
       OR risk_category = p_risk_category
    GROUP BY risk_category, gender
    ORDER BY FIELD(risk_category, 'Low', 'Medium', 'High'), gender ASC;
END //

-- 4. CGPA-band analysis filtered by minimum CGPA lower bound (e.g., 3.00 or 0.00 for all)
CREATE PROCEDURE sp_cgpa_band_analysis(IN p_min_cgpa DECIMAL(3,2))
BEGIN
    SELECT
        b.cgpa_range,
        COUNT(s.student_id) AS student_count,
        ROUND(AVG(m.has_depression + m.has_anxiety + m.has_panic_attack), 2) AS avg_burden_score,
        SUM(m.has_depression) AS depression_count,
        ROUND(100.0 * SUM(m.has_depression) / COUNT(s.student_id), 2) AS depression_pct,
        SUM(m.has_anxiety) AS anxiety_count,
        ROUND(100.0 * SUM(m.has_anxiety) / COUNT(s.student_id), 2) AS anxiety_pct,
        SUM(m.has_panic_attack) AS panic_attack_count,
        ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(s.student_id), 2) AS panic_attack_pct
    FROM cgpa_bands b
    INNER JOIN students s ON b.cgpa_band_id = s.cgpa_band_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    WHERE b.min_cgpa >= COALESCE(p_min_cgpa, 0.00)
    GROUP BY b.cgpa_band_id, b.cgpa_range, b.band_order
    ORDER BY b.band_order ASC;
END //

DELIMITER ;

-- 5. Sample procedure calls
CALL sp_course_mental_health_summary('Computing & IT');
CALL sp_risk_category_summary(NULL);
CALL sp_cgpa_band_analysis(3.00);
