-- ============================================================================
-- Script: phase_5_data_quality/04_domain_validation.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 5 - Data Quality)
-- Description: Read-only domain, range, and categorical consistency checks
--              based strictly on documented schema rules in 02_create_tables.sql.
-- Note: study_hours and sleep_duration columns do NOT exist in
--       student_mental_health_db and are documented as N/A in README.md.
-- ============================================================================

USE student_mental_health_db;

-- 1. Validate normalized domain & range constraints (All expected = 0)
SELECT
    SUM(age IS NOT NULL AND (age < 15 OR age > 60)) AS invalid_age_schema_rule,
    SUM(age IS NOT NULL AND (age < 18 OR age > 24)) AS outside_observed_survey_age,
    SUM(study_year NOT BETWEEN 1 AND 4) AS invalid_study_year,
    SUM(gender NOT IN ('Female', 'Male')) AS invalid_gender,
    SUM(marital_status NOT IN (0, 1)) AS invalid_marital_status
FROM students;

SELECT
    SUM(min_cgpa < 0.00 OR min_cgpa > 4.00) AS invalid_min_cgpa,
    SUM(max_cgpa < min_cgpa OR max_cgpa > 4.00) AS invalid_max_cgpa
FROM cgpa_bands;

SELECT
    SUM(has_depression NOT IN (0, 1)) AS invalid_depression,
    SUM(has_anxiety NOT IN (0, 1)) AS invalid_anxiety,
    SUM(has_panic_attack NOT IN (0, 1)) AS invalid_panic_attack,
    SUM(sought_specialist_treatment NOT IN (0, 1)) AS invalid_treatment
FROM mental_health_responses;

-- 2. Audit inconsistent raw categorical labels in raw_survey_responses
--    (Demonstrates why SQL standardization in 04_data_import.sql was needed)
SELECT
    SUM(raw_cgpa <> TRIM(raw_cgpa)) AS raw_cgpa_trailing_spaces,
    SUM(raw_course <> TRIM(raw_course)) AS raw_course_trailing_spaces,
    COUNT(DISTINCT raw_course COLLATE utf8mb4_bin) AS raw_distinct_course_variants,
    (SELECT COUNT(*) FROM courses) AS cleaned_distinct_courses,
    COUNT(DISTINCT raw_study_year COLLATE utf8mb4_bin) AS raw_study_year_case_variants
FROM raw_survey_responses;
