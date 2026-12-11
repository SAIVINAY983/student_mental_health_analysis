-- ============================================================================
-- Script: phase_5_data_quality/03_referential_integrity.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 5 - Data Quality)
-- Description: Read-only referential integrity and orphan-record checks
--              across students, mental_health_responses, courses, and cgpa_bands.
-- ============================================================================

USE student_mental_health_db;

-- 1. Consolidated orphan & referential integrity counts (All expected = 0)
SELECT
    (SELECT COUNT(*)
     FROM students s
     LEFT JOIN mental_health_responses m ON s.student_id = m.student_id
     WHERE m.student_id IS NULL) AS students_without_responses,

    (SELECT COUNT(*)
     FROM mental_health_responses m
     LEFT JOIN students s ON m.student_id = s.student_id
     WHERE s.student_id IS NULL) AS responses_without_students,

    (SELECT COUNT(*)
     FROM students s
     LEFT JOIN courses c ON s.course_id = c.course_id
     WHERE c.course_id IS NULL) AS invalid_course_references,

    (SELECT COUNT(*)
     FROM students s
     LEFT JOIN cgpa_bands b ON s.cgpa_band_id = b.cgpa_band_id
     WHERE b.cgpa_band_id IS NULL) AS invalid_cgpa_references;

-- 2. Check for unused lookup rows in courses (Expected: 0 rows)
SELECT c.course_id, c.course_name, c.discipline_group
FROM courses c
LEFT JOIN students s ON c.course_id = s.course_id
WHERE s.student_id IS NULL;

-- 3. Check for unused lookup rows in cgpa_bands (Expected: 0 rows)
SELECT b.cgpa_band_id, b.cgpa_range
FROM cgpa_bands b
LEFT JOIN students s ON b.cgpa_band_id = s.cgpa_band_id
WHERE s.student_id IS NULL;
