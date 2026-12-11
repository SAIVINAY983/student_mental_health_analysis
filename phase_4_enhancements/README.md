# Phase 4 Enhancements — Advanced SQL & Performance Analysis

This folder extends **Student Mental Health Analysis Using MySQL** (`student_mental_health_db`) **without modifying** any existing tables, views, procedures, records, or `sql/01`–`13` scripts.

---

## 1. Survey Indicator Classification Rules (`vw_student_risk_classification`)
Because `student_mental_health_db` contains binary self-reported indicators (`has_depression`, `has_anxiety`, `has_panic_attack`) rather than a numeric clinical score, `vw_student_risk_classification` computes:

`indicator_burden_score = has_depression + has_anxiety + has_panic_attack` (range `0`–`3`)

| `indicator_burden_score` | `risk_category` | Meaning |
|---:|---|---|
| `0` | `Low` | No indicators reported |
| `1` | `Medium` | Single indicator reported |
| `2` or `3` | `High` | Multiple co-occurring indicators reported |

> **Disclaimer:** This is a descriptive survey-indicator grouping for SQL analytics only—**not** a medical diagnosis or clinical stress scale.

---

## 2. Dataset Scope & Limitations
- Columns such as **sleep duration**, **study hours**, and a numeric **stress score** do **not** exist in `original_dataset.csv` and are not fabricated.
- `students.age` has `1` `NULL` value (automatically excluded by `AVG`, `MIN`, `MAX`).
- Sample size is `n = 101` respondents; subgroup percentages (especially `n <= 4` in lower CGPA bands) are descriptive only.

---

## 3. Files & SQL Concepts Demonstrated

| File | Objects / Concepts |
|---|---|
| `01_risk_classification.sql` | `CREATE OR REPLACE VIEW vw_student_risk_classification`, `CASE WHEN`, window `SUM(COUNT(*)) OVER ()` |
| `02_advanced_analytics.sql` | Top-N `ORDER BY ... LIMIT`, `GROUP BY`, `HAVING`, `INNER JOIN`, CTEs (`WITH`), scalar subquery, `MIN`/`MAX`/`AVG` |
| `03_window_functions.sql` | `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, `PARTITION BY`, cumulative `SUM() OVER` |
| `04_performance_optimization.sql` | `SHOW INDEX`, `EXPLAIN`, non-duplicate index `idx_courses_discipline` on `courses(discipline_group)` |
| `05_stored_procedures.sql` | `INFORMATION_SCHEMA.ROUTINES` check, `DELIMITER //`, `sp_course_mental_health_summary`, `sp_risk_category_summary`, `sp_cgpa_band_analysis` |

---

## 4. Execution Order & Verified Results

All 5 scripts executed cleanly in **MySQL 8.0.46** (`0` errors), preserving all `101` student and `101` mental health response records:

1. **`01_risk_classification.sql` — COMPLETED**
   - Created `vw_student_risk_classification` without modifying existing views.
   - Verified distribution (`Result #3`): `Low` = **37** (`36.63%`, `0` treated), `Medium` = **36** (`35.64%`, `0` treated), `High` = **28** (`27.72%`, `6` treated).
2. **`02_advanced_analytics.sql` — COMPLETED**
   - Top 10 (`Result #2`): All 10 students with `indicator_burden_score = 3` (`student_id = 29` sought treatment).
   - Course averages (`Result #3`, `n >= 2`): Highest in `BIT` (`1.70`, `n=10`) and `Psychology` (`1.67`, `n=3`); lowest in `Biomedical Science` (`0.00`, `n=4`).
   - Risk category treatment rate (`Result #6`): `High` = `21.43%` (`6/28`), `Medium` = `0.00%` (`0/36`), `Low` = `0.00%` (`0/37`).
3. **`03_window_functions.sql` — COMPLETED**
   - Verified `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()` by `study_year` (`Result #2`), all `37` courses ranked within `discipline_group` (`Result #3`), and cumulative gender totals (`Female` = `75`, `Male` = `26`) across CGPA bands (`Result #4`).
4. **`04_performance_optimization.sql` — COMPLETED**
   - Executed `9 statements` in `973ms`, inspecting `SHOW INDEX` and creating non-duplicate `idx_courses_discipline` on `courses(discipline_group)`.
5. **`05_stored_procedures.sql` — COMPLETED**
   - Checked `INFORMATION_SCHEMA.ROUTINES` (`Result #2`: 2 existing procedures, zero conflicts).
   - Created and verified `sp_course_mental_health_summary('Computing & IT')` (`Result #11.1`), `sp_risk_category_summary(NULL)` (`Result #12.1`), and `sp_cgpa_band_analysis(3.00)` (`Result #13.1`).
