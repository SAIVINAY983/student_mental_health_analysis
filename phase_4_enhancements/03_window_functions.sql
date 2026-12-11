-- ============================================================================
-- Script: phase_4_enhancements/03_window_functions.sql
-- Project: Student Mental Health Analysis Using MySQL (Phase 4 Enhancements)
-- Description: Demonstrates ROW_NUMBER(), RANK(), DENSE_RANK(), PARTITION BY,
--              CTEs, CASE WHEN, and aggregate functions.
-- ============================================================================

USE student_mental_health_db;

-- 1. Rank students within each Study Year by indicator burden score
WITH ranked_by_year AS (
    SELECT
        study_year,
        student_id,
        gender,
        course_name,
        indicator_burden_score,
        risk_category,
        ROW_NUMBER() OVER (
            PARTITION BY study_year
            ORDER BY indicator_burden_score DESC, sought_specialist_treatment DESC, student_id ASC
        ) AS year_row_num,
        RANK() OVER (
            PARTITION BY study_year
            ORDER BY indicator_burden_score DESC
        ) AS year_burden_rank,
        DENSE_RANK() OVER (
            PARTITION BY study_year
            ORDER BY indicator_burden_score DESC
        ) AS year_burden_dense_rank
    FROM vw_student_risk_classification
)
SELECT
    study_year,
    year_row_num,
    year_burden_rank,
    year_burden_dense_rank,
    student_id,
    gender,
    course_name,
    indicator_burden_score,
    risk_category
FROM ranked_by_year
WHERE year_row_num <= 3
ORDER BY study_year ASC, year_row_num ASC;

-- 2. Rank courses within each Discipline Group by average indicator burden
WITH course_stats AS (
    SELECT
        discipline_group,
        course_name,
        COUNT(*) AS student_count,
        ROUND(AVG(indicator_burden_score), 2) AS avg_burden_score,
        SUM(CASE WHEN risk_category = 'High' THEN 1 ELSE 0 END) AS high_risk_count
    FROM vw_student_risk_classification
    GROUP BY discipline_group, course_name
)
SELECT
    discipline_group,
    course_name,
    student_count,
    avg_burden_score,
    high_risk_count,
    DENSE_RANK() OVER (
        PARTITION BY discipline_group
        ORDER BY avg_burden_score DESC, student_count DESC
    ) AS rank_in_discipline
FROM course_stats
ORDER BY discipline_group ASC, rank_in_discipline ASC, course_name ASC;

-- 3. Cumulative student count across CGPA bands partitioned by Gender
WITH gender_cgpa_counts AS (
    SELECT
        gender,
        band_order,
        cgpa_range,
        COUNT(*) AS student_count,
        SUM(CASE WHEN risk_category = 'High' THEN 1 ELSE 0 END) AS high_risk_count
    FROM vw_student_risk_classification
    GROUP BY gender, band_order, cgpa_range
)
SELECT
    gender,
    cgpa_range,
    student_count,
    SUM(student_count) OVER (
        PARTITION BY gender
        ORDER BY band_order ASC
    ) AS cumulative_students_in_gender,
    high_risk_count
FROM gender_cgpa_counts
ORDER BY gender ASC, band_order ASC;
