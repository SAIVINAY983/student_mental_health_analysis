-- ============================================================================
-- Script: 07_joins.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Multi-table relational analysis using INNER JOIN, LEFT JOIN,
--              and RIGHT JOIN across students, courses, cgpa_bands, and
--              mental_health_responses.
-- ============================================================================

USE student_mental_health_db;

-- 1. INNER JOIN: Full student profile joined across all 4 normalized tables
SELECT
    s.student_id,
    s.gender,
    s.age,
    c.course_name,
    c.discipline_group,
    s.study_year,
    b.cgpa_range,
    m.has_depression,
    m.has_anxiety,
    m.has_panic_attack,
    m.sought_specialist_treatment
FROM students s
INNER JOIN courses c ON s.course_id = c.course_id
INNER JOIN cgpa_bands b ON s.cgpa_band_id = b.cgpa_band_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
ORDER BY b.band_order DESC, s.student_id ASC
LIMIT 20;

-- 2. INNER JOIN: Mental health indicators across CGPA bands (ordered numerically)
SELECT
    b.cgpa_range,
    COUNT(s.student_id) AS student_count,
    SUM(m.has_depression) AS depression_count,
    ROUND(100.0 * SUM(m.has_depression) / COUNT(s.student_id), 2) AS depression_pct,
    SUM(m.has_anxiety) AS anxiety_count,
    ROUND(100.0 * SUM(m.has_anxiety) / COUNT(s.student_id), 2) AS anxiety_pct,
    SUM(m.has_panic_attack) AS panic_attack_count,
    ROUND(100.0 * SUM(m.has_panic_attack) / COUNT(s.student_id), 2) AS panic_attack_pct
FROM cgpa_bands b
INNER JOIN students s ON b.cgpa_band_id = s.cgpa_band_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY b.cgpa_band_id, b.cgpa_range, b.band_order
ORDER BY b.band_order ASC;

-- 3. LEFT JOIN: Ensure every standardized course appears even if filtered
--    (e.g., showing count of Year 4 students per discipline group)
SELECT
    c.discipline_group,
    COUNT(s.student_id) AS year4_student_count,
    COALESCE(SUM(m.has_depression), 0) AS year4_depression_count
FROM courses c
LEFT JOIN students s
    ON c.course_id = s.course_id
   AND s.study_year = 4
LEFT JOIN mental_health_responses m
    ON s.student_id = m.student_id
GROUP BY c.discipline_group
ORDER BY year4_student_count DESC, c.discipline_group ASC;

-- 4. RIGHT JOIN: Verify all CGPA bands are represented and inspect
--    specialist treatment counts per CGPA band
SELECT
    b.cgpa_range,
    COUNT(s.student_id) AS total_students,
    COALESCE(SUM(m.sought_specialist_treatment), 0) AS specialist_treatment_count
FROM students s
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
RIGHT JOIN cgpa_bands b ON s.cgpa_band_id = b.cgpa_band_id
GROUP BY b.cgpa_band_id, b.cgpa_range, b.band_order
ORDER BY b.band_order ASC;
