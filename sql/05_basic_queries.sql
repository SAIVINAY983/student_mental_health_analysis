-- ============================================================================
-- Script: 05_basic_queries.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Demonstrates foundational SQL querying (SELECT, WHERE,
--              ORDER BY, DISTINCT, LIMIT, LIKE, BETWEEN) on cleaned data.
-- ============================================================================

USE student_mental_health_db;

-- 1. Preview the first 10 student records ordered by survey submission time
SELECT
    student_id,
    survey_timestamp,
    gender,
    age,
    marital_status,
    study_year
FROM students
ORDER BY survey_timestamp ASC, student_id ASC
LIMIT 10;

-- 2. List all distinct standardized courses and their discipline groups
SELECT DISTINCT
    course_name,
    discipline_group
FROM courses
ORDER BY discipline_group ASC, course_name ASC;

-- 3. Filter students aged between 20 and 23 (inclusive) using BETWEEN
SELECT
    student_id,
    gender,
    age,
    study_year
FROM students
WHERE age BETWEEN 20 AND 23
ORDER BY age ASC, student_id ASC;

-- 4. Find all courses related to 'Islamic' or 'Science' using LIKE
SELECT
    course_id,
    course_name,
    discipline_group
FROM courses
WHERE course_name LIKE '%Islamic%'
   OR course_name LIKE '%Science%'
ORDER BY course_name ASC;

-- 5. Identify students with missing age (data quality edge case preserved as NULL)
SELECT
    student_id,
    survey_timestamp,
    gender,
    age,
    study_year
FROM students
WHERE age IS NULL;

-- 6. List students who sought specialist treatment
SELECT
    s.student_id,
    s.gender,
    s.age,
    s.study_year,
    m.has_depression,
    m.has_anxiety,
    m.has_panic_attack
FROM students s
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
WHERE m.sought_specialist_treatment = 1
ORDER BY s.student_id ASC;

-- 7. Top 5 oldest respondents in the survey
SELECT
    student_id,
    gender,
    age,
    marital_status,
    study_year
FROM students
WHERE age IS NOT NULL
ORDER BY age DESC, student_id ASC
LIMIT 5;
