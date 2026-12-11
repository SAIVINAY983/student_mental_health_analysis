-- ============================================================================
-- Script: 12_stored_procedures.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Parameterized stored procedures for interactive cohort
--              filtering and reporting.
-- ============================================================================

USE student_mental_health_db;

DROP PROCEDURE IF EXISTS sp_get_summary_by_study_year;
DROP PROCEDURE IF EXISTS sp_get_course_mental_health_report;

DELIMITER //

-- 1. Stored Procedure: Get mental health summary for a specific study year (1-4)
CREATE PROCEDURE sp_get_summary_by_study_year(IN p_study_year TINYINT UNSIGNED)
BEGIN
    SELECT
        study_year,
        gender,
        COUNT(*) AS student_count,
        SUM(has_depression) AS depression_count,
        ROUND(100.0 * SUM(has_depression) / COUNT(*), 2) AS depression_pct,
        SUM(has_anxiety) AS anxiety_count,
        ROUND(100.0 * SUM(has_anxiety) / COUNT(*), 2) AS anxiety_pct,
        SUM(has_panic_attack) AS panic_attack_count,
        ROUND(100.0 * SUM(has_panic_attack) / COUNT(*), 2) AS panic_attack_pct,
        SUM(sought_specialist_treatment) AS specialist_treatment_count
    FROM vw_student_mental_health_profile
    WHERE study_year = p_study_year
    GROUP BY study_year, gender
    ORDER BY gender ASC;
END //

-- 2. Stored Procedure: Filter courses by minimum respondent count
CREATE PROCEDURE sp_get_course_mental_health_report(IN p_min_students INT)
BEGIN
    SELECT
        course_name,
        discipline_group,
        COUNT(*) AS student_count,
        SUM(has_depression) AS depression_count,
        ROUND(100.0 * SUM(has_depression) / COUNT(*), 2) AS depression_pct,
        SUM(has_anxiety) AS anxiety_count,
        ROUND(100.0 * SUM(has_anxiety) / COUNT(*), 2) AS anxiety_pct,
        SUM(has_panic_attack) AS panic_attack_count,
        ROUND(100.0 * SUM(has_panic_attack) / COUNT(*), 2) AS panic_attack_pct
    FROM vw_student_mental_health_profile
    GROUP BY course_name, discipline_group
    HAVING COUNT(*) >= p_min_students
    ORDER BY student_count DESC, depression_pct DESC;
END //

DELIMITER ;

-- Test stored procedures
CALL sp_get_summary_by_study_year(1);
CALL sp_get_course_mental_health_report(3);
