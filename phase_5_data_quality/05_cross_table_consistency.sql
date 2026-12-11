-- ============================================================================
-- Script: phase_5_data_quality/05_cross_table_consistency.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 5 - Data Quality)
-- Description: Read-only cross-table reconciliation between raw_survey_responses,
--              students, mental_health_responses, courses, and cgpa_bands.
-- ============================================================================

USE student_mental_health_db;

-- 1. Cross-table record count reconciliation
SELECT
    (SELECT COUNT(*) FROM raw_survey_responses) AS raw_records,
    (SELECT COUNT(*) FROM students) AS student_records,
    (SELECT COUNT(*) FROM mental_health_responses) AS response_records,
    (SELECT COUNT(*) FROM courses) AS course_records,
    (SELECT COUNT(*) FROM cgpa_bands) AS cgpa_band_records;

-- 2. Reconcile raw_survey_responses vs normalized students & mental_health_responses
--    (Expected: 0 mismatches across all fields)
SELECT
    COUNT(*) AS total_joined_rows,
    SUM(
        CASE
            WHEN NOT (NULLIF(TRIM(r.raw_age), '') COLLATE utf8mb4_0900_ai_ci <=> CAST(s.age AS CHAR) COLLATE utf8mb4_0900_ai_ci)
            THEN 1 ELSE 0
        END
    ) AS age_mismatches,
    SUM(CASE WHEN TRIM(r.raw_gender) <> s.gender THEN 1 ELSE 0 END) AS gender_mismatches,
    SUM(
        CASE
            WHEN (CASE WHEN TRIM(r.raw_marital_status) = 'Yes' THEN 1 ELSE 0 END) <> s.marital_status
            THEN 1 ELSE 0
        END
    ) AS marital_mismatches,
    SUM(
        CASE
            WHEN (CASE WHEN TRIM(r.raw_depression) = 'Yes' THEN 1 ELSE 0 END) <> m.has_depression
            THEN 1 ELSE 0
        END
    ) AS depression_mismatches,
    SUM(
        CASE
            WHEN (CASE WHEN TRIM(r.raw_anxiety) = 'Yes' THEN 1 ELSE 0 END) <> m.has_anxiety
            THEN 1 ELSE 0
        END
    ) AS anxiety_mismatches,
    SUM(
        CASE
            WHEN (CASE WHEN TRIM(r.raw_panic_attack) = 'Yes' THEN 1 ELSE 0 END) <> m.has_panic_attack
            THEN 1 ELSE 0
        END
    ) AS panic_mismatches,
    SUM(
        CASE
            WHEN (CASE WHEN TRIM(r.raw_specialist_treatment) = 'Yes' THEN 1 ELSE 0 END) <> m.sought_specialist_treatment
            THEN 1 ELSE 0
        END
    ) AS treatment_mismatches
FROM raw_survey_responses r
INNER JOIN students s ON r.raw_id = s.student_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id;

-- 3. Course-to-discipline mapping consistency (every course has 1 discipline_group)
SELECT
    COUNT(*) AS total_courses,
    COUNT(DISTINCT course_name) AS unique_course_names,
    COUNT(DISTINCT discipline_group) AS unique_discipline_groups
FROM courses;
