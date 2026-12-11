# Resume-Ready Project Description

## Project Title
**Student Mental Health Analysis Using MySQL**

## Technologies Used
MySQL 8.0+, SQL (DDL, DML, DQL, TCL), MySQL Workbench, Git, GitHub

## Resume Bullet Points
- Designed and implemented a normalized **3NF relational database (`student_mental_health_db`)** in **MySQL 8.0** across 5 tables (`raw_survey_responses`, `courses`, `cgpa_bands`, `students`, `mental_health_responses`) with primary/foreign keys, `UNIQUE`, `NOT NULL`, `ENUM`, and `CHECK` constraints.
- Built a reproducible SQL-only data cleaning and transactional ETL pipeline (`START TRANSACTION` / `COMMIT`) to standardize 101 raw Kaggle survey records—resolving mixed timestamp formats (`STR_TO_DATE`), trailing whitespace, mixed casing, 49 raw course variants into 37 standardized courses, and preserving 1 missing age as `NULL`.
- Authored 13 modular SQL scripts implementing multi-table joins, subqueries, chained CTEs, window functions (`RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`, cumulative `SUM() OVER`), reusable views, and parameterized stored procedures (`DELIMITER //`) to analyze mental health indicator prevalence and treatment-seeking gaps.
- Added targeted composite secondary indexes (`idx_students_gender_year`, `idx_mhr_indicators`, `idx_students_timestamp`) and verified index utilization (`type = ref` / `eq_ref`) via `SHOW INDEX` and `EXPLAIN` execution plans.

## Concise 2-Line Interview Explanation
> "I built a pure MySQL 8.0 analytics project that transforms a messy 101-row student mental health survey CSV into a normalized 3NF relational database with SQL-only data cleaning, transactional ETL, CTEs, window functions, stored procedures, and `EXPLAIN`-verified indexing. The analysis surfaces descriptive patterns—such as 63.37% of respondents reporting at least one indicator while only 6 sought specialist treatment—without making unsupported causal claims."

## SQL Skills Demonstrated
- **Database Design & Integrity:** 3NF Normalization, ER Modeling, Primary/Foreign Keys, `UNIQUE`, `NOT NULL`, `ENUM`, `CHECK`
- **Data Cleaning & ETL:** `STR_TO_DATE`, `COALESCE`, `NULLIF`, `TRIM`, `COLLATE utf8mb4_bin`, `CASE` mapping, `START TRANSACTION` / `COMMIT`
- **Querying & Analytics:** `JOIN` (`INNER`, `LEFT`, `RIGHT`), Subqueries (Scalar, `IN`, `EXISTS`, Correlated), `GROUP BY` / `HAVING`, CTEs (`WITH`), Window Functions (`RANK`, `DENSE_RANK`, `ROW_NUMBER`, `PARTITION BY`, `SUM() OVER`)
- **Database Objects & Tuning:** `VIEW`, `PROCEDURE`, Secondary `INDEX`, `SHOW INDEX`, `EXPLAIN`
