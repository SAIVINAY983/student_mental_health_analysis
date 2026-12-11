-- ============================================================================
-- Script: 13_indexes_optimization.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Creates targeted secondary indexes for common analytical
--              filter/group patterns and demonstrates query plan inspection
--              with EXPLAIN.
-- ============================================================================

USE student_mental_health_db;

-- ----------------------------------------------------------------------------
-- 1. Create Secondary Indexes (idempotent drop-and-create pattern)
-- ----------------------------------------------------------------------------
-- Note: Foreign keys (course_id, cgpa_band_id, student_id) already have
--       automatically created InnoDB indexes. These additional indexes
--       support demographic, academic year, and indicator-combination queries.

CREATE INDEX idx_students_gender_year
    ON students (gender, study_year);

CREATE INDEX idx_students_timestamp
    ON students (survey_timestamp);

CREATE INDEX idx_mhr_indicators
    ON mental_health_responses (has_depression, has_anxiety, has_panic_attack);

-- Inspect indexes on core tables
SHOW INDEX FROM students;
SHOW INDEX FROM mental_health_responses;

-- ----------------------------------------------------------------------------
-- 2. Query Execution Plan Inspection with EXPLAIN
-- ----------------------------------------------------------------------------
EXPLAIN
SELECT
    s.gender,
    s.study_year,
    COUNT(*) AS student_count,
    SUM(m.has_depression) AS depression_count
FROM students s
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
WHERE s.gender = 'Female'
  AND s.study_year = 1
GROUP BY s.gender, s.study_year;

EXPLAIN
SELECT
    student_id,
    sought_specialist_treatment
FROM mental_health_responses
WHERE has_depression = 1
  AND has_anxiety = 1
  AND has_panic_attack = 1;
