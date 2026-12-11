-- ============================================================================
-- Script: phase_5_data_quality/02_duplicate_detection.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 5 - Data Quality)
-- Description: Read-only duplicate detection using GROUP BY and HAVING across
--              students, mental_health_responses, and raw_survey_responses.
-- ============================================================================

USE student_mental_health_db;

-- 1. Duplicate student_id check in students (Expected: 0 rows)
SELECT student_id, COUNT(*) AS occurrence_count
FROM students
GROUP BY student_id
HAVING COUNT(*) > 1;

-- 2. Duplicate student_id or response_id check in mental_health_responses (Expected: 0 rows)
SELECT student_id, COUNT(*) AS occurrence_count
FROM mental_health_responses
GROUP BY student_id
HAVING COUNT(*) > 1;

-- 3. Duplicate student profile check ignoring student_id (Expected: 0 rows)
SELECT
    survey_timestamp,
    gender,
    age,
    marital_status,
    course_id,
    study_year,
    cgpa_band_id,
    COUNT(*) AS duplicate_count
FROM students
GROUP BY
    survey_timestamp,
    gender,
    age,
    marital_status,
    course_id,
    study_year,
    cgpa_band_id
HAVING COUNT(*) > 1;

-- 4. Duplicate raw survey submissions (with timestamp) (Expected: 0 rows)
SELECT
    raw_timestamp, raw_gender, raw_age, raw_course, raw_study_year, raw_cgpa,
    raw_marital_status, raw_depression, raw_anxiety, raw_panic_attack,
    raw_specialist_treatment,
    COUNT(*) AS duplicate_count
FROM raw_survey_responses
GROUP BY
    raw_timestamp, raw_gender, raw_age, raw_course, raw_study_year, raw_cgpa,
    raw_marital_status, raw_depression, raw_anxiety, raw_panic_attack,
    raw_specialist_treatment
HAVING COUNT(*) > 1;

-- 5. Near-duplicate raw survey submissions ignoring timestamp (Expected: 0 rows)
SELECT
    raw_gender, raw_age, raw_course, raw_study_year, raw_cgpa,
    raw_marital_status, raw_depression, raw_anxiety, raw_panic_attack,
    raw_specialist_treatment,
    COUNT(*) AS duplicate_count
FROM raw_survey_responses
GROUP BY
    raw_gender, raw_age, raw_course, raw_study_year, raw_cgpa,
    raw_marital_status, raw_depression, raw_anxiety, raw_panic_attack,
    raw_specialist_treatment
HAVING COUNT(*) > 1;
