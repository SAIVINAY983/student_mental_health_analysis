-- ============================================================================
-- Script: 04_data_import.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Populates lookup tables (cgpa_bands, courses) and transforms
--              cleaned records from raw_survey_responses into students and
--              mental_health_responses using an explicit transaction.
-- ============================================================================

USE student_mental_health_db;

-- Clear normalized tables in reverse dependency order for idempotent re-runs
-- (Executed before START TRANSACTION because ALTER TABLE causes an implicit commit)
DELETE FROM mental_health_responses;
DELETE FROM students;
DELETE FROM courses;
DELETE FROM cgpa_bands;

ALTER TABLE cgpa_bands AUTO_INCREMENT = 1;
ALTER TABLE courses AUTO_INCREMENT = 1;
ALTER TABLE students AUTO_INCREMENT = 1;
ALTER TABLE mental_health_responses AUTO_INCREMENT = 1;

START TRANSACTION;

-- ----------------------------------------------------------------------------
-- 1. Populate cgpa_bands Lookup Table
-- ----------------------------------------------------------------------------
INSERT INTO cgpa_bands (cgpa_range, min_cgpa, max_cgpa, band_order)
VALUES
    ('0 - 1.99',    0.00, 1.99, 1),
    ('2.00 - 2.49', 2.00, 2.49, 2),
    ('2.50 - 2.99', 2.50, 2.99, 3),
    ('3.00 - 3.49', 3.00, 3.49, 4),
    ('3.50 - 4.00', 3.50, 4.00, 5);

-- ----------------------------------------------------------------------------
-- 2. Populate Standardized courses Lookup Table
-- ----------------------------------------------------------------------------
INSERT INTO courses (course_name, discipline_group)
VALUES
    ('Accounting',              'Business & Economics'),
    ('ALA',                     'Languages & Literature'),
    ('Banking Studies',         'Business & Economics'),
    ('BCS',                     'Computing & IT'),
    ('BENL',                    'Languages & Literature'),
    ('Biomedical Science',      'Health & Life Sciences'),
    ('Biotechnology',           'Health & Life Sciences'),
    ('BIT',                     'Computing & IT'),
    ('Business Administration', 'Business & Economics'),
    ('Communication',           'Social Sciences & Humanities'),
    ('CTS',                     'Computing & IT'),
    ('Diploma Nursing',         'Health & Life Sciences'),
    ('Diploma TESL',            'Education & Languages'),
    ('Economics',               'Business & Economics'),
    ('Engineering',             'Engineering'),
    ('ENM',                     'Business & Economics'),
    ('Fiqh',                    'Islamic Studies'),
    ('Fiqh Fatwa',              'Islamic Studies'),
    ('Human Resources',         'Business & Economics'),
    ('Human Sciences',          'Social Sciences & Humanities'),
    ('Islamic Education',       'Islamic Studies'),
    ('IT',                      'Computing & IT'),
    ('KENMS',                   'Business & Economics'),
    ('KIRKHS',                  'Islamic Studies'),
    ('KOE',                     'Engineering'),
    ('Kop',                     'Health & Life Sciences'),
    ('Law',                     'Law'),
    ('Malcom',                  'Social Sciences & Humanities'),
    ('Marine Science',          'Health & Life Sciences'),
    ('Mathematics',             'Natural Sciences'),
    ('MHSC',                    'Social Sciences & Humanities'),
    ('Nursing',                 'Health & Life Sciences'),
    ('Pendidikan Islam',        'Islamic Studies'),
    ('Psychology',              'Social Sciences & Humanities'),
    ('Radiography',             'Health & Life Sciences'),
    ('TAASL',                   'Education & Languages'),
    ('Usuluddin',               'Islamic Studies');

-- ----------------------------------------------------------------------------
-- 3. Transform & Load Cleaned Records into students
--    Preserves raw_id alignment via temporary mapping or deterministic order.
-- ----------------------------------------------------------------------------
INSERT INTO students (
    student_id,
    survey_timestamp,
    gender,
    age,
    marital_status,
    course_id,
    study_year,
    cgpa_band_id
)
SELECT
    r.raw_id AS student_id,
    COALESCE(
        STR_TO_DATE(TRIM(r.raw_timestamp), '%d/%m/%Y %H:%i:%s'),
        STR_TO_DATE(TRIM(r.raw_timestamp), '%d/%m/%Y %H:%i')
    ) AS survey_timestamp,
    TRIM(r.raw_gender) AS gender,
    CAST(NULLIF(TRIM(r.raw_age), '') AS UNSIGNED) AS age,
    CASE WHEN TRIM(r.raw_marital_status) = 'Yes' THEN 1 ELSE 0 END AS marital_status,
    c.course_id,
    CAST(SUBSTRING_INDEX(LOWER(TRIM(r.raw_study_year)), ' ', -1) AS UNSIGNED) AS study_year,
    b.cgpa_band_id
FROM raw_survey_responses r
INNER JOIN courses c
    ON c.course_name = CASE LOWER(TRIM(r.raw_course))
        WHEN 'accounting'              THEN 'Accounting'
        WHEN 'ala'                     THEN 'ALA'
        WHEN 'banking studies'         THEN 'Banking Studies'
        WHEN 'bcs'                     THEN 'BCS'
        WHEN 'benl'                    THEN 'BENL'
        WHEN 'biomedical science'      THEN 'Biomedical Science'
        WHEN 'biotechnology'           THEN 'Biotechnology'
        WHEN 'bit'                     THEN 'BIT'
        WHEN 'business administration' THEN 'Business Administration'
        WHEN 'communication'           THEN 'Communication'
        WHEN 'cts'                     THEN 'CTS'
        WHEN 'diploma nursing'         THEN 'Diploma Nursing'
        WHEN 'diploma tesl'            THEN 'Diploma TESL'
        WHEN 'econs'                   THEN 'Economics'
        WHEN 'engin'                   THEN 'Engineering'
        WHEN 'engine'                  THEN 'Engineering'
        WHEN 'engineering'             THEN 'Engineering'
        WHEN 'enm'                     THEN 'ENM'
        WHEN 'fiqh'                    THEN 'Fiqh'
        WHEN 'fiqh fatwa'              THEN 'Fiqh Fatwa'
        WHEN 'human resources'         THEN 'Human Resources'
        WHEN 'human sciences'          THEN 'Human Sciences'
        WHEN 'irkhs'                   THEN 'KIRKHS'
        WHEN 'islamic education'       THEN 'Islamic Education'
        WHEN 'it'                      THEN 'IT'
        WHEN 'kenms'                   THEN 'KENMS'
        WHEN 'kirkhs'                  THEN 'KIRKHS'
        WHEN 'koe'                     THEN 'KOE'
        WHEN 'kop'                     THEN 'Kop'
        WHEN 'law'                     THEN 'Law'
        WHEN 'laws'                    THEN 'Law'
        WHEN 'malcom'                  THEN 'Malcom'
        WHEN 'marine science'          THEN 'Marine Science'
        WHEN 'mathemathics'            THEN 'Mathematics'
        WHEN 'mhsc'                    THEN 'MHSC'
        WHEN 'nursing'                 THEN 'Nursing'
        WHEN 'pendidikan islam'        THEN 'Pendidikan Islam'
        WHEN 'psychology'              THEN 'Psychology'
        WHEN 'radiography'             THEN 'Radiography'
        WHEN 'taasl'                   THEN 'TAASL'
        WHEN 'usuluddin'               THEN 'Usuluddin'
        ELSE TRIM(r.raw_course)
    END
INNER JOIN cgpa_bands b
    ON b.cgpa_range = TRIM(r.raw_cgpa)
ORDER BY r.raw_id;

-- ----------------------------------------------------------------------------
-- 4. Load Mental Health Indicators into mental_health_responses
-- ----------------------------------------------------------------------------
INSERT INTO mental_health_responses (
    student_id,
    has_depression,
    has_anxiety,
    has_panic_attack,
    sought_specialist_treatment
)
SELECT
    r.raw_id AS student_id,
    CASE WHEN TRIM(r.raw_depression) = 'Yes' THEN 1 ELSE 0 END AS has_depression,
    CASE WHEN TRIM(r.raw_anxiety) = 'Yes' THEN 1 ELSE 0 END AS has_anxiety,
    CASE WHEN TRIM(r.raw_panic_attack) = 'Yes' THEN 1 ELSE 0 END AS has_panic_attack,
    CASE WHEN TRIM(r.raw_specialist_treatment) = 'Yes' THEN 1 ELSE 0 END AS sought_specialist_treatment
FROM raw_survey_responses r
ORDER BY r.raw_id;

COMMIT;

-- ----------------------------------------------------------------------------
-- 5. Post-Import Verification
-- ----------------------------------------------------------------------------
SELECT
    (SELECT COUNT(*) FROM raw_survey_responses)    AS staging_rows,
    (SELECT COUNT(*) FROM courses)                 AS standardized_courses,
    (SELECT COUNT(*) FROM cgpa_bands)              AS cgpa_band_count,
    (SELECT COUNT(*) FROM students)                AS students_loaded,
    (SELECT COUNT(*) FROM mental_health_responses) AS responses_loaded;
