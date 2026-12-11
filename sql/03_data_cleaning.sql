-- ============================================================================
-- Script: 03_data_cleaning.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Loads raw CSV data into raw_survey_responses (staging) and
--              performs SQL-based data quality auditing: missing values,
--              duplicate detection, timestamp format validation, and
--              categorical standardization checks.
-- ============================================================================

USE student_mental_health_db;

-- ----------------------------------------------------------------------------
-- 1. Load Raw CSV into Staging Table
--    Note: Requires local_infile=ON in MySQL client & server.
--    In MySQL CLI (from repo root):
--      mysql --local-infile=1 -u root -p < sql/03_data_cleaning.sql
--    In MySQL Workbench:
--      1. Run: SET GLOBAL local_infile = 1;
--      2. Add OPT_LOCAL_INFILE=1 in Connection -> Advanced -> Others.
--      3. Replace the relative path below with the absolute forward-slash path
--         if Workbench is not launched from the repository root:
--         'c:/Users/saivi/OneDrive/Documents/Student_Mental_Health_Analysis/dataset/original_dataset.csv'
-- ----------------------------------------------------------------------------
TRUNCATE TABLE raw_survey_responses;

-- Alternative for MySQL CLI with --local-infile=1:
-- LOAD DATA LOCAL INFILE 'dataset/original_dataset.csv'
-- INTO TABLE raw_survey_responses
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\r\n' IGNORE 1 LINES
-- (raw_timestamp, raw_gender, raw_age, raw_course, raw_study_year, raw_cgpa,
--  raw_marital_status, raw_depression, raw_anxiety, raw_panic_attack, raw_specialist_treatment);

-- Portable SQL-only staging load (verbatim 101 rows from dataset/original_dataset.csv)
INSERT INTO raw_survey_responses (
    raw_timestamp,
    raw_gender,
    raw_age,
    raw_course,
    raw_study_year,
    raw_cgpa,
    raw_marital_status,
    raw_depression,
    raw_anxiety,
    raw_panic_attack,
    raw_specialist_treatment
) VALUES
    ('8/7/2020 12:02', 'Female', '18', 'Engineering', 'year 1', '3.00 - 3.49', 'No', 'Yes', 'No', 'Yes', 'No'),
    ('8/7/2020 12:04', 'Male', '21', 'Islamic education', 'year 2', '3.00 - 3.49', 'No', 'No', 'Yes', 'No', 'No'),
    ('8/7/2020 12:05', 'Male', '19', 'BIT', 'Year 1', '3.00 - 3.49', 'No', 'Yes', 'Yes', 'Yes', 'No'),
    ('8/7/2020 12:06', 'Female', '22', 'Laws', 'year 3', '3.00 - 3.49', 'Yes', 'Yes', 'No', 'No', 'No'),
    ('8/7/2020 12:13', 'Male', '23', 'Mathemathics', 'year 4', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 12:31', 'Male', '19', 'Engineering', 'Year 2', '3.50 - 4.00', 'No', 'No', 'No', 'Yes', 'No'),
    ('8/7/2020 12:32', 'Female', '23', 'Pendidikan islam', 'year 2', '3.50 - 4.00 ', 'Yes', 'Yes', 'No', 'Yes', 'No'),
    ('8/7/2020 12:33', 'Female', '18', 'BCS', 'year 1', '3.50 - 4.00', 'No', 'No', 'Yes', 'No', 'No'),
    ('8/7/2020 12:35', 'Female', '19', 'Human Resources', 'Year 2', '2.50 - 2.99', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 12:39', 'Male', '18', 'Irkhs', 'year 1', '3.50 - 4.00', 'No', 'No', 'Yes', 'Yes', 'No'),
    ('8/7/2020 12:39', 'Female', '20', 'Psychology', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 12:39', 'Female', '24', 'Engineering', 'Year 3', '3.50 - 4.00', 'Yes', 'Yes', 'No', 'No', 'No'),
    ('8/7/2020 12:40', 'Female', '18', 'BCS', 'year 1', '3.00 - 3.49', 'No', 'Yes', 'No', 'No', 'No'),
    ('8/7/2020 12:41', 'Male', '19', 'Engineering', 'year 1', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 12:43', 'Female', '18', 'KENMS', 'Year 2', '3.50 - 4.00', 'No', 'No', 'Yes', 'No', 'No'),
    ('8/7/2020 12:43', 'Male', '24', 'BCS', 'Year 3', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 12:46', 'Female', '24', 'Accounting ', 'year 3', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 12:52', 'Female', '24', 'ENM', 'year 4', '3.00 - 3.49', 'Yes', 'Yes', 'Yes', 'Yes', 'No'),
    ('8/7/2020 13:05', 'Female', '20', 'BIT', 'Year 2', '3.50 - 4.00', 'No', 'No', 'Yes', 'No', 'No'),
    ('8/7/2020 13:07', 'Female', '18', 'Marine science', 'year 2', '3.50 - 4.00', 'Yes', 'Yes', 'Yes', 'Yes', 'No'),
    ('8/7/2020 13:12', 'Female', '19', 'Engineering', 'year 1', '3.00 - 3.49', 'No', 'No', 'No', 'Yes', 'No'),
    ('8/7/2020 13:13', 'Female', '18', 'KOE', 'Year 2', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 13:13', 'Female', '24', 'BCS', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 13:15', 'Female', '24', 'Engineering', 'year 1', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 13:17', 'Female', '23', 'BCS', 'Year 3', '3.50 - 4.00', 'No', 'Yes', 'Yes', 'Yes', 'No'),
    ('8/7/2020 13:29', 'Female', '18', 'Banking Studies', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 13:35', 'Female', '19', 'Engineering', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 13:41', 'Male', '18', 'Engineering', 'Year 2', '3.00 - 3.49', 'Yes', 'Yes', 'Yes', 'No', 'No'),
    ('8/7/2020 13:58', 'Female', '24', 'BIT', 'Year 3', '3.50 - 4.00', 'Yes', 'Yes', 'Yes', 'Yes', 'Yes'),
    ('8/7/2020 14:05', 'Female', '24', 'BCS', 'year 4', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 14:27', 'Female', '23', 'Business Administration', 'Year 2', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 14:29', 'Male', '18', 'BCS', 'year 2', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 14:29', 'Male', '19', 'BCS', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'Yes', 'No'),
    ('8/7/2020 14:31', 'Male', '18', 'BCS', 'Year 2', '3.50 - 4.00', 'Yes', 'Yes', 'Yes', 'No', 'Yes'),
    ('8/7/2020 14:41', 'Female', '19', 'BIT', 'year 1', '3.00 - 3.49', 'No', 'Yes', 'Yes', 'Yes', 'No'),
    ('8/7/2020 14:43', 'Female', '18', 'Engineering', 'year 1', '2.00 - 2.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 14:43', 'Female', '18', 'Law', 'Year 3', '3.00 - 3.49', 'No', 'Yes', 'Yes', 'No', 'No'),
    ('8/7/2020 14:45', 'Female', '19', 'BIT', 'year 1', '2.50 - 2.99', 'No', 'Yes', 'Yes', 'Yes', 'No'),
    ('8/7/2020 14:47', 'Female', '18', 'KIRKHS', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 14:56', 'Female', '24', 'Engineering', 'Year 2', '2.50 - 2.99', 'Yes', 'Yes', 'No', 'Yes', 'Yes'),
    ('8/7/2020 14:57', 'Female', '24', 'BIT', 'Year 3', '3.00 - 3.49', 'No', 'No', 'Yes', 'No', 'No'),
    ('8/7/2020 14:57', 'Female', '22', 'Engineering', 'year 4', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 14:58', 'Female', '20', 'Usuluddin ', 'year 2', '3.00 - 3.49', 'No', 'Yes', 'No', 'No', 'No'),
    ('8/7/2020 15:07', 'Male', '', 'BIT', 'year 1', '0 - 1.99', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 15:08', 'Male', '23', 'TAASL', 'year 2', '3.50 - 4.00', 'No', 'No', 'No', 'Yes', 'No'),
    ('8/7/2020 15:09', 'Male', '18', 'BCS', 'year 1', '3.50 - 4.00', 'No', 'No', 'Yes', 'Yes', 'No'),
    ('8/7/2020 15:12', 'Female', '19', 'Engineering', 'year 1', '3.50 - 4.00', 'No', 'No', 'Yes', 'No', 'No'),
    ('8/7/2020 15:14', 'Female', '18', 'Engine', 'year 4', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 15:14', 'Male', '24', 'BCS', 'year 2', '3.00 - 3.49', 'No', 'Yes', 'No', 'No', 'No'),
    ('8/7/2020 15:18', 'Female', '24', 'BCS', 'year 3', '3.50 - 4.00', 'No', 'No', 'No', 'Yes', 'No'),
    ('8/7/2020 15:27', 'Female', '23', 'ALA', 'year 1', '2.50 - 2.99', 'Yes', 'Yes', 'No', 'Yes', 'Yes'),
    ('8/7/2020 15:37', 'Female', '18', 'BCS', 'year 2', '3.50 - 4.00', 'No', 'No', 'Yes', 'No', 'No'),
    ('8/7/2020 15:47', 'Female', '19', 'Biomedical science', 'year 3', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 15:48', 'Female', '20', 'koe', 'year 3', '3.00 - 3.49', 'Yes', 'Yes', 'Yes', 'Yes', 'No'),
    ('8/7/2020 15:57', 'Female', '19', 'BCS', 'year 1', '3.50 - 4.00', 'No', 'Yes', 'No', 'Yes', 'Yes'),
    ('8/7/2020 15:58', 'Male', '21', 'BCS', 'year 1', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 16:08', 'Male', '23', 'Kirkhs', 'Year 3', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 16:21', 'Female', '20', 'BENL', 'Year 3', '3.00 - 3.49', 'No', 'Yes', 'Yes', 'No', 'No'),
    ('8/7/2020 16:22', 'Female', '18', 'BCS', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 16:34', 'Female', '23', 'Benl', 'year 1', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 16:34', 'Female', '18', 'IT', 'Year 3', '3.00 - 3.49', 'No', 'No', 'No', 'Yes', 'No'),
    ('8/7/2020 16:53', 'Female', '19', 'BCS', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 17:05', 'Female', '18', 'CTS', 'Year 1', '3.50 - 4.00', 'No', 'No', 'No', 'Yes', 'No'),
    ('8/7/2020 17:37', 'Female', '24', 'engin', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'Yes', 'No'),
    ('8/7/2020 17:46', 'Female', '24', 'Engine', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 17:50', 'Female', '23', 'Econs', 'year 1', '3.50 - 4.00', 'No', 'Yes', 'Yes', 'No', 'No'),
    ('8/7/2020 18:10', 'Female', '18', 'KOE', 'Year 3', '3.00 - 3.49', 'No', 'No', 'Yes', 'No', 'No'),
    ('8/7/2020 18:11', 'Male', '19', 'MHSC', 'Year 3', '3.00 - 3.49', 'Yes', 'Yes', 'No', 'Yes', 'No'),
    ('8/7/2020 19:05', 'Female', '18', 'Malcom', 'year 1', '3.50 - 4.00', 'No', 'Yes', 'No', 'No', 'No'),
    ('8/7/2020 19:32', 'Female', '24', 'Kop', 'year 4', '3.00 - 3.49', 'No', 'No', 'Yes', 'No', 'No'),
    ('8/7/2020 20:36', 'Female', '24', 'Biomedical science', 'year 1', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('8/7/2020 21:21', 'Female', '18', 'Laws', 'Year 3', '3.50 - 4.00', 'No', 'No', 'No', 'Yes', 'No'),
    ('8/7/2020 22:35', 'Female', '19', 'BIT', 'Year 3', '3.00 - 3.49', 'Yes', 'Yes', 'No', 'No', 'No'),
    ('9/7/2020 6:57', 'Male', '18', 'Biomedical science', 'year 1', '0 - 1.99', 'No', 'No', 'No', 'No', 'No'),
    ('9/7/2020 11:43', 'Male', '24', 'BIT', 'Year 3', '3.50 - 4.00', 'No', 'No', 'Yes', 'No', 'No'),
    ('9/7/2020 11:57', 'Female', '24', 'KOE', 'year 1', '3.50 - 4.00', 'No', 'No', 'Yes', 'Yes', 'No'),
    ('9/7/2020 13:15', 'Female', '23', 'Engineering', 'year 1', '3.00 - 3.49', 'No', 'Yes', 'No', 'No', 'No'),
    ('9/7/2020 18:24', 'Female', '18', 'Human Sciences ', 'Year 2', '3.00 - 3.49', 'No', 'No', 'No', 'Yes', 'No'),
    ('13/07/2020 10:07:32', 'Female', '19', 'Biotechnology', 'Year 3', '0 - 1.99', 'No', 'No', 'No', 'No', 'No'),
    ('13/07/2020 10:10:30', 'Female', '18', 'Engineering', 'year 4', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('13/07/2020 10:11:26', 'Female', '24', 'Communication ', 'Year 2', '3.50 - 4.00', 'Yes', 'Yes', 'Yes', 'Yes', 'No'),
    ('13/07/2020 10:12:18', 'Female', '24', 'Diploma Nursing', 'year 2', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('13/07/2020 10:12:26', 'Female', '19', 'Engineering', 'year 1', '3.00 - 3.49', 'No', 'Yes', 'Yes', 'No', 'No'),
    ('13/07/2020 10:12:28', 'Female', '19', 'Pendidikan Islam ', 'Year 2', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('13/07/2020 10:14:46', 'Male', '23', 'Radiography', 'year 1', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('13/07/2020 10:33:47', 'Female', '18', 'psychology', 'year 1', '3.50 - 4.00', 'No', 'Yes', 'Yes', 'No', 'Yes'),
    ('13/07/2020 10:34:08', 'Female', '19', 'Fiqh fatwa ', 'Year 3', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No'),
    ('13/07/2020 11:46:13', 'Female', '18', 'psychology', 'year 1', '3.50 - 4.00', 'No', 'Yes', 'Yes', 'Yes', 'No'),
    ('13/07/2020 11:49:02', 'Male', '24', 'BIT', 'year 1', '3.00 - 3.49', 'No', 'No', 'Yes', 'No', 'No'),
    ('13/07/2020 11:54:58', 'Male', '24', 'Engineering', 'Year 2', '2.00 - 2.49', 'No', 'No', 'No', 'Yes', 'No'),
    ('13/07/2020 13:57:11', 'Female', '23', 'DIPLOMA TESL', 'Year 3', '3.50 - 4.00', 'No', 'No', 'No', 'Yes', 'No'),
    ('13/07/2020 14:38:12', 'Male', '18', 'Koe', 'Year 2', '3.00 - 3.49', 'No', 'No', 'Yes', 'No', 'No'),
    ('13/07/2020 14:48:05', 'Female', '19', 'KOE', 'year 2', '3.00 - 3.49', 'Yes', 'Yes', 'No', 'No', 'No'),
    ('13/07/2020 16:15:13', 'Female', '18', 'BENL', 'year 1', '3.00 - 3.49', 'No', 'Yes', 'No', 'No', 'No'),
    ('13/07/2020 17:30:44', 'Female', '24', 'Fiqh', 'Year 3', '0 - 1.99', 'No', 'No', 'No', 'Yes', 'No'),
    ('13/07/2020 19:08:32', 'Female', '18', 'Islamic Education', 'year 1', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('13/07/2020 19:56:49', 'Female', '21', 'BCS', 'year 1', '3.50 - 4.00', 'No', 'No', 'Yes', 'No', 'No'),
    ('13/07/2020 21:21:42', 'Male', '18', 'Engineering', 'Year 2', '3.00 - 3.49', 'No', 'Yes', 'Yes', 'No', 'No'),
    ('13/07/2020 21:22:56', 'Female', '19', 'Nursing ', 'Year 3', '3.50 - 4.00', 'Yes', 'Yes', 'No', 'Yes', 'No'),
    ('13/07/2020 21:23:57', 'Female', '23', 'Pendidikan Islam', 'year 4', '3.50 - 4.00', 'No', 'No', 'No', 'No', 'No'),
    ('18/07/2020 20:16:21', 'Male', '20', 'Biomedical science', 'Year 2', '3.00 - 3.49', 'No', 'No', 'No', 'No', 'No');

-- Verify raw row count (Expected: 101)
SELECT COUNT(*) AS total_raw_rows FROM raw_survey_responses;

-- ----------------------------------------------------------------------------
-- 2. Missing Value Identification
-- ----------------------------------------------------------------------------
SELECT
    SUM(CASE WHEN NULLIF(TRIM(raw_timestamp), '') IS NULL THEN 1 ELSE 0 END)            AS missing_timestamp,
    SUM(CASE WHEN NULLIF(TRIM(raw_gender), '') IS NULL THEN 1 ELSE 0 END)               AS missing_gender,
    SUM(CASE WHEN NULLIF(TRIM(raw_age), '') IS NULL THEN 1 ELSE 0 END)                  AS missing_age,
    SUM(CASE WHEN NULLIF(TRIM(raw_course), '') IS NULL THEN 1 ELSE 0 END)               AS missing_course,
    SUM(CASE WHEN NULLIF(TRIM(raw_study_year), '') IS NULL THEN 1 ELSE 0 END)           AS missing_study_year,
    SUM(CASE WHEN NULLIF(TRIM(raw_cgpa), '') IS NULL THEN 1 ELSE 0 END)                 AS missing_cgpa,
    SUM(CASE WHEN NULLIF(TRIM(raw_marital_status), '') IS NULL THEN 1 ELSE 0 END)       AS missing_marital_status,
    SUM(CASE WHEN NULLIF(TRIM(raw_depression), '') IS NULL THEN 1 ELSE 0 END)           AS missing_depression,
    SUM(CASE WHEN NULLIF(TRIM(raw_anxiety), '') IS NULL THEN 1 ELSE 0 END)              AS missing_anxiety,
    SUM(CASE WHEN NULLIF(TRIM(raw_panic_attack), '') IS NULL THEN 1 ELSE 0 END)         AS missing_panic_attack,
    SUM(CASE WHEN NULLIF(TRIM(raw_specialist_treatment), '') IS NULL THEN 1 ELSE 0 END) AS missing_specialist_treatment
FROM raw_survey_responses;

-- Inspect the exact row(s) with missing Age
SELECT *
FROM raw_survey_responses
WHERE NULLIF(TRIM(raw_age), '') IS NULL;

-- ----------------------------------------------------------------------------
-- 3. Duplicate Detection
-- ----------------------------------------------------------------------------
-- 3a. Exact duplicate rows across all survey attributes (excluding raw_id)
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

-- 3b. Near-duplicates ignoring timestamp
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

-- ----------------------------------------------------------------------------
-- 4. Data Validation & Inconsistent Categorical Value Audit
-- ----------------------------------------------------------------------------
-- 4a. Check study year casing inconsistencies (case-sensitive collation)
SELECT
    raw_study_year COLLATE utf8mb4_bin AS raw_study_year_exact,
    COUNT(*) AS row_count
FROM raw_survey_responses
GROUP BY raw_study_year COLLATE utf8mb4_bin
ORDER BY raw_study_year_exact;

-- 4b. Check CGPA trailing whitespace / distinct bands (case-sensitive)
SELECT
    CONCAT('[', raw_cgpa COLLATE utf8mb4_bin, ']') AS raw_cgpa_bracketed,
    COUNT(*) AS row_count
FROM raw_survey_responses
GROUP BY raw_cgpa_bracketed
ORDER BY raw_cgpa_bracketed;

-- 4c. Check course variants (casing, trailing whitespace, typos, synonyms)
SELECT
    CONCAT('[', raw_course COLLATE utf8mb4_bin, ']') AS raw_course_bracketed,
    COUNT(*) AS row_count
FROM raw_survey_responses
GROUP BY raw_course_bracketed
ORDER BY LOWER(TRIM(raw_course_bracketed)), raw_course_bracketed;

-- 4d. Validate binary Yes/No columns for unexpected values
SELECT 'marital_status' AS column_name, raw_marital_status AS raw_value, COUNT(*) AS cnt
FROM raw_survey_responses WHERE raw_marital_status NOT IN ('Yes', 'No')
GROUP BY raw_marital_status
UNION ALL
SELECT 'depression', raw_depression, COUNT(*)
FROM raw_survey_responses WHERE raw_depression NOT IN ('Yes', 'No')
GROUP BY raw_depression
UNION ALL
SELECT 'anxiety', raw_anxiety, COUNT(*)
FROM raw_survey_responses WHERE raw_anxiety NOT IN ('Yes', 'No')
GROUP BY raw_anxiety
UNION ALL
SELECT 'panic_attack', raw_panic_attack, COUNT(*)
FROM raw_survey_responses WHERE raw_panic_attack NOT IN ('Yes', 'No')
GROUP BY raw_panic_attack
UNION ALL
SELECT 'specialist_treatment', raw_specialist_treatment, COUNT(*)
FROM raw_survey_responses WHERE raw_specialist_treatment NOT IN ('Yes', 'No')
GROUP BY raw_specialist_treatment;

-- 4e. Validate mixed timestamp parsing (DD/MM/YYYY H:i vs DD/MM/YYYY HH:i:s)
SELECT
    raw_id,
    raw_timestamp,
    COALESCE(
        STR_TO_DATE(TRIM(raw_timestamp), '%d/%m/%Y %H:%i:%s'),
        STR_TO_DATE(TRIM(raw_timestamp), '%d/%m/%Y %H:%i')
    ) AS parsed_timestamp
FROM raw_survey_responses
WHERE COALESCE(
    STR_TO_DATE(TRIM(raw_timestamp), '%d/%m/%Y %H:%i:%s'),
    STR_TO_DATE(TRIM(raw_timestamp), '%d/%m/%Y %H:%i')
) IS NULL;
