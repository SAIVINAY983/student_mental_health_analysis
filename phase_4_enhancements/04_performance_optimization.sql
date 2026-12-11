-- ============================================================================
-- Script: phase_4_enhancements/04_performance_optimization.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 4 Enhancements)
-- Description: Inspects existing indexes, analyzes key analytical queries
--              with EXPLAIN, and adds a non-duplicate composite index on
--              courses(discipline_group) if not already present.
-- ============================================================================

USE student_mental_health_db;

-- 1. Inspect existing indexes across all normalized tables
SHOW INDEX FROM courses;
SHOW INDEX FROM cgpa_bands;
SHOW INDEX FROM students;
SHOW INDEX FROM mental_health_responses;

-- 2. EXPLAIN Query A: Discipline-level filtering (currently scans courses)
EXPLAIN
SELECT
    c.course_name,
    COUNT(*) AS student_count,
    SUM(m.has_depression) AS depression_count
FROM courses c
INNER JOIN students s ON c.course_id = s.course_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
WHERE c.discipline_group = 'Computing & IT'
GROUP BY c.course_id, c.course_name;

-- 3. EXPLAIN Query B: Risk-category / indicator-combination lookup
EXPLAIN
SELECT
    s.gender,
    s.study_year,
    COUNT(*) AS high_risk_students
FROM students s
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
WHERE (m.has_depression + m.has_anxiety + m.has_panic_attack) >= 2
GROUP BY s.gender, s.study_year;

-- 4. Recommended Non-Duplicate Index: courses(discipline_group)
--    courses currently has only PRIMARY(course_id) and uq_courses_name(course_name).
--    Adding idx_courses_discipline speeds up discipline_group filters.
--    (Run once; drop first if re-running, or skip if already created.)
CREATE INDEX idx_courses_discipline
    ON courses (discipline_group);

-- 5. Re-run EXPLAIN Query A after index creation to verify idx_courses_discipline
EXPLAIN
SELECT
    c.course_name,
    COUNT(*) AS student_count,
    SUM(m.has_depression) AS depression_count
FROM courses c
INNER JOIN students s ON c.course_id = s.course_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
WHERE c.discipline_group = 'Computing & IT'
GROUP BY c.course_id, c.course_name;
