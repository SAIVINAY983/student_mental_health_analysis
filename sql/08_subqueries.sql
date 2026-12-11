-- ============================================================================
-- Script: 08_subqueries.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Demonstrates scalar, IN, EXISTS, correlated, and derived-table
--              subqueries for comparative mental health analysis.
-- ============================================================================

USE student_mental_health_db;

-- 1. Scalar Subquery: Courses with depression rate above overall survey average
SELECT
    c.course_name,
    c.discipline_group,
    COUNT(*) AS student_count,
    SUM(m.has_depression) AS depression_count,
    ROUND(100.0 * SUM(m.has_depression) / COUNT(*), 2) AS course_depression_pct
FROM students s
INNER JOIN courses c ON s.course_id = c.course_id
INNER JOIN mental_health_responses m ON s.student_id = m.student_id
GROUP BY c.course_id, c.course_name, c.discipline_group
HAVING COUNT(*) >= 3
   AND (SUM(m.has_depression) / COUNT(*)) > (
       SELECT AVG(has_depression) FROM mental_health_responses
   )
ORDER BY course_depression_pct DESC, student_count DESC;

-- 2. IN Subquery: Students enrolled in courses with >= 10 respondents
SELECT
    s.student_id,
    s.gender,
    s.age,
    c.course_name,
    s.study_year
FROM students s
INNER JOIN courses c ON s.course_id = c.course_id
WHERE s.course_id IN (
    SELECT course_id
    FROM students
    GROUP BY course_id
    HAVING COUNT(*) >= 10
)
ORDER BY c.course_name ASC, s.student_id ASC;

-- 3. EXISTS Subquery: Discipline groups where at least one student sought
--    specialist treatment
SELECT
    c.discipline_group,
    COUNT(DISTINCT c.course_id) AS course_count
FROM courses c
WHERE EXISTS (
    SELECT 1
    FROM students s
    INNER JOIN mental_health_responses m ON s.student_id = m.student_id
    WHERE s.course_id = c.course_id
      AND m.sought_specialist_treatment = 1
)
GROUP BY c.discipline_group
ORDER BY c.discipline_group ASC;

-- 4. Derived Table Subquery: Co-occurrence breakdown of indicator counts (0-3)
SELECT
    indicator_count,
    COUNT(*) AS student_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM mental_health_responses), 2) AS pct_of_total,
    SUM(sought_specialist_treatment) AS sought_treatment_count
FROM (
    SELECT
        student_id,
        (has_depression + has_anxiety + has_panic_attack) AS indicator_count,
        sought_specialist_treatment
    FROM mental_health_responses
) AS burden_summary
GROUP BY indicator_count
ORDER BY indicator_count ASC;

-- 5. Correlated Subquery: Students older than the average age of their study year
SELECT
    s.student_id,
    s.study_year,
    s.age,
    s.gender
FROM students s
WHERE s.age IS NOT NULL
  AND s.age > (
      SELECT AVG(s2.age)
      FROM students s2
      WHERE s2.study_year = s.study_year
        AND s2.age IS NOT NULL
  )
ORDER BY s.study_year ASC, s.age DESC;
