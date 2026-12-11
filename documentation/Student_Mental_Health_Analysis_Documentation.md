# Student Mental Health Analysis Using MySQL — Project Documentation

## 1. Project Overview
**Student Mental Health Analysis Using MySQL** is a strictly SQL-only relational database and data analytics project built on MySQL 8.0+. It transforms a raw Kaggle student mental health survey CSV into a Third Normal Form (3NF) relational schema (`student_mental_health_db`), performs SQL-based data cleaning and standardization, and answers analytical questions using foundational, intermediate, and advanced SQL.

## 2. Problem Statement
Raw survey exports often suffer from inconsistent formatting, mixed casing, trailing whitespace, missing values, and denormalized flat structures that hinder reliable querying. This project demonstrates how to:
1. Audit and clean raw survey data using MySQL 8.0+ without external scripting languages.
2. Model survey responses in a normalized 3NF relational database with strong integrity constraints.
3. Analyze demographic, academic, and mental health indicator patterns using views, CTEs, window functions, stored procedures, and indexes.

## 3. Objectives
- Preserve the unmodified raw dataset (`dataset/original_dataset.csv`).
- Design and document a normalized 3NF schema (`student_mental_health_db`).
- Standardize 49 raw course string variants, mixed-case study years, trailing-space CGPA strings, and mixed timestamp formats.
- Implement reproducible, well-documented SQL scripts covering basic querying through query plan optimization (`EXPLAIN`).
- Distinguish descriptive associations from causation and avoid unsupported clinical claims.

## 4. Dataset Description
- **File:** `dataset/original_dataset.csv`
- **Size:** 101 survey records, 11 raw columns.
- **Columns:** `Timestamp`, `Choose your gender`, `Age`, `What is your course?`, `Your current year of Study`, `What is your CGPA?`, `Marital status`, `Do you have Depression?`, `Do you have Anxiety?`, `Do you have Panic attack?`, `Did you seek any specialist for a treatment?`.
- **Known Data Quality Issues:** 1 missing `Age` value; mixed `M/D/YYYY H:MM` and `DD/MM/YYYY HH:MM:SS` timestamps; trailing spaces in course names and 1 CGPA record; mixed casing in study year (`year 1` vs `Year 1`) and courses (`KOE`/`koe`/`Koe`); course synonyms and typos (`Engineering`/`Engine`/`engin`, `Law`/`Laws`, `Mathemathics`).

## 5. Technology Stack
- **Database:** MySQL Server 8.0+
- **Language:** SQL (DDL, DML, DQL, TCL, Stored Procedures, Views)
- **Client Tool:** MySQL Workbench / MySQL CLI
- **Version Control & Docs:** Git, GitHub, Markdown

## 6. Database Architecture & ER Diagram
See [database_design.md](database_design.md), [data_dictionary.md](data_dictionary.md), and [ER_Diagram.png](ER_Diagram.png).

### Tables
1. **`raw_survey_responses`** — Staging table holding raw CSV fields prior to cleaning.
2. **`courses`** — Standardized course names (`UNIQUE`) and `discipline_group` classifications.
3. **`cgpa_bands`** — Ordered CGPA interval lookup (`min_cgpa`, `max_cgpa`, `band_order`).
4. **`students`** — Cleaned respondent demographics and academic attributes with `CHECK` and `FOREIGN KEY` constraints.
5. **`mental_health_responses`** — 1-to-1 dependent fact table storing binary indicators and treatment-seeking status.

## 7. Data Cleaning Process (`03_data_cleaning.sql` & `04_data_import.sql`)
- **Staging Load:** `LOAD DATA LOCAL INFILE` loads all 101 rows into `raw_survey_responses`.
- **Missing Values:** `NULLIF(TRIM(raw_age), '')` converts the empty `Age` string to SQL `NULL`.
- **Timestamp Standardization:** `COALESCE(STR_TO_DATE(..., '%d/%m/%Y %H:%i:%s'), STR_TO_DATE(..., '%d/%m/%Y %H:%i'))` parses both timestamp formats into `DATETIME`.
- **String Standardization:** `LOWER(TRIM(...))` and a deterministic `CASE` mapping resolve whitespace, casing, typos (`Mathemathics` → `Mathematics`), and synonyms (`engin`/`Engine` → `Engineering`, `Laws` → `Law`, `Irkhs` → `KIRKHS`).
- **Transactional Import:** `04_data_import.sql` wraps all normalized `INSERT`s inside `START TRANSACTION ... COMMIT;`.

## 8. SQL Concepts Implemented
| Script | Focus Area | Key SQL Concepts |
|---|---|---|
| `01_create_database.sql` | Database Setup | `DROP DATABASE IF EXISTS`, `CREATE DATABASE`, `utf8mb4` |
| `02_create_tables.sql` | Schema & Constraints | `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `CHECK`, `ENUM` |
| `03_data_cleaning.sql` | Data Quality Audit | `LOAD DATA LOCAL INFILE`, `NULLIF`, `TRIM`, `COLLATE utf8mb4_bin`, `STR_TO_DATE`, `HAVING` |
| `04_data_import.sql` | ETL & Transactions | `START TRANSACTION`, `COMMIT`, `CASE` standardization, `SUBSTRING_INDEX`, `CAST` |
| `05_basic_queries.sql` | Basic DQL | `SELECT`, `WHERE`, `ORDER BY`, `DISTINCT`, `LIMIT`, `LIKE`, `BETWEEN`, `IS NULL` |
| `06_aggregate_analysis.sql` | Aggregations | `GROUP BY`, `HAVING`, `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `ROUND`, `CASE` |
| `07_joins.sql` | Relational Joins | `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, `COALESCE` |
| `08_subqueries.sql` | Subqueries | Scalar, `IN`, `EXISTS`, correlated subqueries, derived tables |
| `09_cte_analysis.sql` | CTEs | `WITH`, chained CTEs, conditional aggregation, cross-tabulation |
| `10_window_functions.sql` | Window Functions | `RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`, `PARTITION BY`, running `SUM() OVER` |
| `11_views.sql` | Views | `CREATE OR REPLACE VIEW` |
| `12_stored_procedures.sql` | Stored Procedures | `DELIMITER //`, `CREATE PROCEDURE`, `IN` parameters, `CALL` |
| `13_indexes_optimization.sql` | Optimization | Secondary `CREATE INDEX`, `SHOW INDEX`, `EXPLAIN` |

## 9. Limitations & Future Enhancements
- **Sample Size:** 101 respondents from a single survey wave limits statistical generalization.
- **Self-Reported Binary Indicators:** `Yes`/`No` responses do not measure severity or clinical diagnosis.
- **Future Enhancements:** Incorporate longitudinal survey waves, add validated severity scales (e.g., PHQ-9/GAD-7 if collected), and add role-based MySQL user privileges.

## 10. Conclusion
This project demonstrates end-to-end SQL data engineering and analytical querying in MySQL 8.0+, from raw CSV auditing through 3NF modeling, transactional ETL, advanced analytics, and index optimization.
