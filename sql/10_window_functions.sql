-- ============================================================================
-- Script: 10_window_functions.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Window function analysis using RANK(), DENSE_RANK(),
--              ROW_NUMBER(), PARTITION BY, and running aggregations.
-- ============================================================================

USE student_mental_health_db;

-- 1. Rank courses (n >= 3) by self-reported depression prevalence
WITH course_summary AS (
    SELECT
        c.course_name,
        c.discipline_group,
        COUNT(*) AS student_count,
        SUM(m.has_depression) AS depression_count,
        ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS depression_pct
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    GROUP BY c.course_id, c.course_name, c.discipline_group
    HAVING COUNT(*) >= 3
)
SELECT
    course_name,
    discipline_group,
    student_count,
    depression_count,
    depression_pct,
    RANK() OVER (ORDER BY depression_pct DESC, student_count DESC) AS depression_rank,
    DENSE_RANK() OVER (ORDER BY depression_pct DESC) AS depression_dense_rank
FROM course_summary
ORDER BY depression_rank ASC, course_name ASC;

-- 2. Partitioned Ranking: Rank CGPA bands within each Gender by Anxiety %
WITH gender_cgpa AS (
    SELECT
        s.gender,
        b.cgpa_range,
        b.band_order,
        COUNT(*) AS student_count,
        SUM(m.has_anxiety) AS anxiety_count,
        ROUND(100.0 * SUM(m.has_anxiety) / COUNT(*), 2) AS anxiety_pct
    FROM students s
    INNER JOIN cgpa_bands b ON s.cgpa_band_id = b.cgpa_band_id
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    GROUP BY s.gender, b.cgpa_band_id, b.cgpa_range, b.band_order
)
SELECT
    gender,
    cgpa_range,
    student_count,
    anxiety_count,
    anxiety_pct,
    DENSE_RANK() OVER (PARTITION BY gender ORDER BY anxiety_pct DESC) AS anxiety_rank_in_gender
FROM gender_cgpa
ORDER BY gender ASC, band_order ASC;

-- 3. ROW_NUMBER(): Identify the first 2 respondents per study year
WITH numbered_students AS (
    SELECT
        s.student_id,
        s.study_year,
        s.survey_timestamp,
        s.gender,
        s.age,
        c.course_name,
        ROW_NUMBER() OVER (
            PARTITION BY s.study_year
            ORDER BY s.survey_timestamp ASC, s.student_id ASC
        ) AS rn_in_year
    FROM students s
    INNER JOIN courses c ON s.course_id = c.course_id
)
SELECT
    study_year,
    rn_in_year,
    student_id,
    survey_timestamp,
    gender,
    age,
    course_name
FROM numbered_students
WHERE rn_in_year <= 2
ORDER BY study_year ASC, rn_in_year ASC;

-- 4. Running Cumulative Survey Submissions by Date
WITH daily_counts AS (
    SELECT
        DATE(survey_timestamp) AS survey_date,
        COUNT(*) AS daily_responses,
        SUM(m.has_depression) AS daily_depression_yes
    FROM students s
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    GROUP BY DATE(survey_timestamp)
)
SELECT
    survey_date,
    daily_responses,
    SUM(daily_responses) OVER (ORDER BY survey_date ASC) AS cumulative_responses,
    daily_depression_yes,
    SUM(daily_depression_yes) OVER (ORDER BY survey_date ASC) AS cumulative_depression_yes
FROM daily_counts
ORDER BY survey_date ASC;
