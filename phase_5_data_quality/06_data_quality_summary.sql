-- ============================================================================
-- Script: phase_5_data_quality/06_data_quality_summary.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 5 - Data Quality)
-- Description: Consolidated read-only Data Quality Summary Report with
--              PASS / PASS_WITH_NOTES / FAIL status indicators.
-- ============================================================================

USE student_mental_health_db;

SELECT
    'Total Raw Survey Records' AS quality_check,
    (SELECT COUNT(*) FROM raw_survey_responses) AS metric_value,
    CASE WHEN (SELECT COUNT(*) FROM raw_survey_responses) = 101 THEN 'PASS' ELSE 'FAIL' END AS status
UNION ALL
SELECT
    'Total Cleaned Student Records',
    (SELECT COUNT(*) FROM students),
    CASE WHEN (SELECT COUNT(*) FROM students) = 101 THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT
    'Total Mental Health Responses',
    (SELECT COUNT(*) FROM mental_health_responses),
    CASE WHEN (SELECT COUNT(*) FROM mental_health_responses) = 101 THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT
    'Missing Age Values (Preserved as NULL)',
    (SELECT COUNT(*) FROM students WHERE age IS NULL),
    CASE WHEN (SELECT COUNT(*) FROM students WHERE age IS NULL) = 1 THEN 'PASS_WITH_NOTES' ELSE 'FAIL' END
UNION ALL
SELECT
    'Duplicate Student Profiles',
    (SELECT COUNT(*) FROM (
        SELECT survey_timestamp, gender, age, marital_status, course_id, study_year, cgpa_band_id
        FROM students
        GROUP BY survey_timestamp, gender, age, marital_status, course_id, study_year, cgpa_band_id
        HAVING COUNT(*) > 1
    ) d),
    CASE WHEN (SELECT COUNT(*) FROM (
        SELECT survey_timestamp, gender, age, marital_status, course_id, study_year, cgpa_band_id
        FROM students
        GROUP BY survey_timestamp, gender, age, marital_status, course_id, study_year, cgpa_band_id
        HAVING COUNT(*) > 1
    ) d2) = 0 THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT
    'Orphan Students (Without Responses)',
    (SELECT COUNT(*) FROM students s LEFT JOIN mental_health_responses m ON s.student_id = m.student_id WHERE m.student_id IS NULL),
    CASE WHEN (SELECT COUNT(*) FROM students s LEFT JOIN mental_health_responses m ON s.student_id = m.student_id WHERE m.student_id IS NULL) = 0 THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT
    'Orphan Responses (Without Students)',
    (SELECT COUNT(*) FROM mental_health_responses m LEFT JOIN students s ON m.student_id = s.student_id WHERE s.student_id IS NULL),
    CASE WHEN (SELECT COUNT(*) FROM mental_health_responses m LEFT JOIN students s ON m.student_id = s.student_id WHERE s.student_id IS NULL) = 0 THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT
    'Invalid Domain / Range Values in Students',
    (SELECT COUNT(*) FROM students WHERE (age IS NOT NULL AND (age < 15 OR age > 60)) OR study_year NOT BETWEEN 1 AND 4 OR marital_status NOT IN (0, 1)),
    CASE WHEN (SELECT COUNT(*) FROM students WHERE (age IS NOT NULL AND (age < 15 OR age > 60)) OR study_year NOT BETWEEN 1 AND 4 OR marital_status NOT IN (0, 1)) = 0 THEN 'PASS' ELSE 'FAIL' END;
