-- ============================================================================
-- Script: phase_5_data_quality/01_null_validation.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 5 - Data Quality)
-- Description: Read-only NULL and blank-string validation across normalized
--              and staging tables, including column-wise missing percentages.
-- ============================================================================

USE student_mental_health_db;

-- 1. Column-wise NULL & missing-percentage report for students
SELECT
    'students' AS table_name,
    COUNT(*) AS total_rows,
    SUM(survey_timestamp IS NULL) AS null_survey_timestamp,
    ROUND(100.0 * SUM(survey_timestamp IS NULL) / COUNT(*), 2) AS pct_missing_timestamp,
    SUM(gender IS NULL) AS null_gender,
    SUM(age IS NULL) AS null_age,
    ROUND(100.0 * SUM(age IS NULL) / COUNT(*), 2) AS pct_missing_age,
    SUM(marital_status IS NULL) AS null_marital_status,
    SUM(course_id IS NULL) AS null_course_id,
    SUM(study_year IS NULL) AS null_study_year,
    SUM(cgpa_band_id IS NULL) AS null_cgpa_band_id
FROM students;

-- 2. Column-wise NULL report for mental_health_responses
SELECT
    'mental_health_responses' AS table_name,
    COUNT(*) AS total_rows,
    SUM(student_id IS NULL) AS null_student_id,
    SUM(has_depression IS NULL) AS null_has_depression,
    SUM(has_anxiety IS NULL) AS null_has_anxiety,
    SUM(has_panic_attack IS NULL) AS null_has_panic_attack,
    SUM(sought_specialist_treatment IS NULL) AS null_sought_treatment
FROM mental_health_responses;

-- 3. Column-wise NULL and blank-string check for courses & cgpa_bands
SELECT
    'courses' AS table_name,
    COUNT(*) AS total_rows,
    SUM(course_name IS NULL OR TRIM(course_name) = '') AS blank_course_name,
    SUM(discipline_group IS NULL OR TRIM(discipline_group) = '') AS blank_discipline_group
FROM courses;

SELECT
    'cgpa_bands' AS table_name,
    COUNT(*) AS total_rows,
    SUM(cgpa_range IS NULL OR TRIM(cgpa_range) = '') AS blank_cgpa_range,
    SUM(min_cgpa IS NULL OR max_cgpa IS NULL OR band_order IS NULL) AS null_numeric_fields
FROM cgpa_bands;

-- 4. Raw staging table (raw_survey_responses) NULL & blank-string audit
SELECT
    'raw_survey_responses' AS table_name,
    COUNT(*) AS total_rows,
    SUM(raw_timestamp IS NULL OR TRIM(raw_timestamp) = '') AS missing_raw_timestamp,
    SUM(raw_gender IS NULL OR TRIM(raw_gender) = '') AS missing_raw_gender,
    SUM(raw_age IS NULL OR TRIM(raw_age) = '') AS missing_raw_age,
    ROUND(100.0 * SUM(raw_age IS NULL OR TRIM(raw_age) = '') / COUNT(*), 2) AS pct_missing_raw_age,
    SUM(raw_course IS NULL OR TRIM(raw_course) = '') AS missing_raw_course,
    SUM(raw_study_year IS NULL OR TRIM(raw_study_year) = '') AS missing_raw_study_year,
    SUM(raw_cgpa IS NULL OR TRIM(raw_cgpa) = '') AS missing_raw_cgpa,
    SUM(raw_marital_status IS NULL OR TRIM(raw_marital_status) = '') AS missing_raw_marital,
    SUM(raw_depression IS NULL OR TRIM(raw_depression) = '') AS missing_raw_depression,
    SUM(raw_anxiety IS NULL OR TRIM(raw_anxiety) = '') AS missing_raw_anxiety,
    SUM(raw_panic_attack IS NULL OR TRIM(raw_panic_attack) = '') AS missing_raw_panic,
    SUM(raw_specialist_treatment IS NULL OR TRIM(raw_specialist_treatment) = '') AS missing_raw_treatment
FROM raw_survey_responses;
