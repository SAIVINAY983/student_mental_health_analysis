# Student Mental Health Analysis Using MySQL

An end-to-end, **SQL-only** relational database engineering and data analytics project built with **MySQL 8.0+**. This project transforms a raw Kaggle student mental health survey CSV (`101` respondents, `11` columns) into a normalized **Third Normal Form (3NF)** database (`student_mental_health_db`), performs SQL-based data auditing and transactional ETL, and answers analytical questions using foundational, intermediate, and advanced SQL.

---

## Problem Statement & Objectives

Raw survey exports frequently contain inconsistent casing, trailing whitespace, mixed date formats, and missing values in flat-file form. This project demonstrates how to manage the complete analytics workflow purely in MySQL:

- Preserve the unmodified raw source dataset (`dataset/original_dataset.csv`).
- Audit and standardize messy survey responses using SQL (`NULLIF`, `TRIM`, `STR_TO_DATE`, `COLLATE utf8mb4_bin`, `CASE`).
- Model the cleaned data in a **5-table 3NF relational schema** with `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `ENUM`, and `CHECK` constraints.
- Analyze demographic, academic (course, year of study, CGPA band), and self-reported mental health patterns while clearly distinguishing **descriptive associations from causation**.
- Optimize analytical queries with secondary indexes and verify execution plans using `EXPLAIN`.

---

## Technology Stack

- **Database Engine:** MySQL Server 8.0+ (verified on `8.0.46`)
- **Query Language:** SQL (DDL, DML, DQL, TCL, Views, Stored Procedures)
- **Client Tool:** MySQL Workbench / MySQL CLI
- **Dataset:** CSV (`dataset/original_dataset.csv`)
- **Documentation & Version Control:** Markdown, Git, GitHub

*Strictly SQL-only: no Python, Node.js, BI tools, or frontend/backend frameworks are used.*

---

## Dataset Description

- **Source:** Kaggle Student Mental Health Survey (`dataset/original_dataset.csv`, preserved unmodified)
- **Size:** `101` survey records, `11` raw columns
- **Attributes:** Submission timestamp, gender, age, course of study, current year of study, CGPA range, marital status, self-reported depression, anxiety, panic attacks, and specialist treatment-seeking status.
- **Data Quality Issues Handled in SQL:**
  - `1` empty `Age` value (preserved as `NULL` in `students.age`)
  - Mixed timestamp formats (`M/D/YYYY H:MM` and `DD/MM/YYYY HH:MM:SS`)
  - Trailing whitespace in course names and `1` CGPA entry (`'3.50 - 4.00 '`)
  - Mixed casing in study year (`year 1` vs `Year 1`) and courses (`KOE`/`koe`/`Koe`)
  - Spelling/synonym variants (`Engineering`/`Engine`/`engin`, `Law`/`Laws`, `Mathemathics` → `Mathematics`, `Irkhs` → `KIRKHS`)

---

## Database Architecture (`student_mental_health_db`)

The database follows a **5-table 3NF relational design** preserving all 11 original survey columns:

1. **`raw_survey_responses`** — Staging table preserving raw CSV strings for SQL quality auditing.
2. **`courses`** — `37` standardized course names mapped to broad `discipline_group` categories.
3. **`cgpa_bands`** — `5` ordered CGPA intervals (`0 - 1.99` through `3.50 - 4.00`) with `min_cgpa`, `max_cgpa`, and `band_order`.
4. **`students`** — `101` cleaned respondent demographic and academic profiles.
5. **`mental_health_responses`** — `101` 1-to-1 dependent records storing the four binary indicators (`has_depression`, `has_anxiety`, `has_panic_attack`, `sought_specialist_treatment`).

![ER Diagram](documentation/ER_Diagram.png)

For detailed schema specifications, see [database_design.md](documentation/database_design.md) and [data_dictionary.md](documentation/data_dictionary.md).

---

## Repository Structure

```text
Student_Mental_Health_Analysis/
├── .gitignore
├── README.md
├── RESUME_PROJECT_DESCRIPTION.md
├── dataset/
│   └── original_dataset.csv
├── sql/
│   ├── 01_create_database.sql
│   ├── 02_create_tables.sql
│   ├── 03_data_cleaning.sql
│   ├── 04_data_import.sql
│   ├── 05_basic_queries.sql
│   ├── 06_aggregate_analysis.sql
│   ├── 07_joins.sql
│   ├── 08_subqueries.sql
│   ├── 09_cte_analysis.sql
│   ├── 10_window_functions.sql
│   ├── 11_views.sql
│   ├── 12_stored_procedures.sql
│   └── 13_indexes_optimization.sql
└── documentation/
    ├── Student_Mental_Health_Analysis_Documentation.md
    ├── database_design.md
    ├── data_dictionary.md
    ├── analytical_findings.md
    ├── SQL_FINAL_VERIFICATION_REPORT.md
    └── ER_Diagram.png
```

---

## SQL Concepts Demonstrated

- **DDL & Integrity Constraints:** `CREATE DATABASE`, `CREATE TABLE`, `PRIMARY KEY`, `FOREIGN KEY` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`/`CASCADE`), `UNIQUE`, `NOT NULL`, `ENUM`, `CHECK`
- **Data Cleaning & Transactions:** `TRUNCATE`, `NULLIF`, `TRIM`, `COLLATE utf8mb4_bin`, `STR_TO_DATE`, `COALESCE`, `START TRANSACTION` / `COMMIT`
- **Basic & Intermediate SQL:** `SELECT`, `WHERE`, `BETWEEN`, `LIKE`, `DISTINCT`, `ORDER BY`, `LIMIT`, `IS NULL`, `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP BY`, `HAVING`, `CASE`, `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, scalar/`IN`/`EXISTS`/derived/correlated subqueries
- **Advanced SQL:** Chained CTEs (`WITH`), conditional aggregation, co-occurrence matrix, `RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`, `PARTITION BY`, cumulative `SUM() OVER`
- **Database Objects & Optimization:** `CREATE OR REPLACE VIEW`, parameterized stored procedures (`DELIMITER //`), composite secondary indexes (`CREATE INDEX`), `SHOW INDEX`, and `EXPLAIN`

---

## Key Analytical Findings (Verified in MySQL 8.0.46)

All findings below are descriptive observations from the `n = 101` survey sample (full tables in [analytical_findings.md](documentation/analytical_findings.md)):

- **Overall Prevalence:** `34.65%` (35/101) reported Depression, `33.66%` (34/101) reported Anxiety, `32.67%` (33/101) reported Panic Attacks, and `64` students (`63.37%`) reported at least one indicator (`36` single, `18` dual, `10` all three).
- **Specialist Treatment Gap:** Only `6` students reported seeking specialist treatment (`5` with dual indicators, `1` with all three indicators; `0` among students with 0 or 1 indicator).
- **Gender Breakdown:** Female respondents (`n = 75`) reported `38.67%` depression, `32.00%` anxiety, and `33.33%` panic attacks; male respondents (`n = 26`) reported `23.08%` depression, `38.46%` anxiety, and `30.77%` panic attacks.
- **Marital Status:** Married respondents (`n = 16`) reported `100.00%` depression vs `22.35%` among single respondents (`n = 85`).
- **CGPA Bands:** In the two largest CGPA bands, `3.00 - 3.49` (`n = 43`) reported `44.19%` depression and `34.88%` anxiety, while `3.50 - 4.00` (`n = 48`) reported `27.08%` depression and `37.50%` anxiety.

---

## Step-by-Step SQL Execution Guide

### 1. Prerequisites
- Install **MySQL Server 8.0+** and **MySQL Workbench** (or use the `mysql` CLI).

### 2. Database Setup & Dataset Import (`01` → `04`)
Open MySQL Workbench, connect to your local MySQL 8.0 instance, and execute the scripts in exact numerical order:
1. `sql/01_create_database.sql` — Creates `student_mental_health_db`.
2. `sql/02_create_tables.sql` — Creates the 5 normalized tables and constraints.
3. `sql/03_data_cleaning.sql` — Loads the 101 verbatim CSV rows into `raw_survey_responses` and runs data-quality audit queries. *(Includes a commented `LOAD DATA LOCAL INFILE` alternative for CLI users.)*
4. `sql/04_data_import.sql` — Seeds `cgpa_bands` and `courses`, then transactionally loads `students` and `mental_health_responses`.

### 3. Verify Record Counts & Data Integrity
```sql
USE student_mental_health_db;

SELECT
    (SELECT COUNT(*) FROM raw_survey_responses) AS raw_records,
    (SELECT COUNT(*) FROM students) AS total_students,
    (SELECT COUNT(*) FROM mental_health_responses) AS total_responses,
    (SELECT COUNT(*) FROM students WHERE age IS NULL) AS missing_age,
    (SELECT COUNT(*) FROM students s
     LEFT JOIN mental_health_responses m ON s.student_id = m.student_id
     WHERE m.student_id IS NULL) AS students_without_responses;
```
**Expected Verified Output:** `raw_records = 101`, `total_students = 101`, `total_responses = 101`, `missing_age = 1`, `students_without_responses = 0`.

### 4. Execute Analytical Queries, Views, Procedures & Indexes (`05` → `13`)
5. `sql/05_basic_queries.sql`
6. `sql/06_aggregate_analysis.sql`
7. `sql/07_joins.sql`
8. `sql/08_subqueries.sql`
9. `sql/09_cte_analysis.sql`
10. `sql/10_window_functions.sql`
11. `sql/11_views.sql` *(creates 3 analytical views)*
12. `sql/12_stored_procedures.sql` *(creates and calls 2 stored procedures; depends on `11_views.sql`)*
13. `sql/13_indexes_optimization.sql` *(creates 3 secondary indexes, runs `SHOW INDEX` and `EXPLAIN`)*

### 5. Inspect Indexes & `EXPLAIN` Execution Plans
In `13_indexes_optimization.sql`, `SHOW INDEX` confirms `idx_students_gender_year`, `idx_students_timestamp`, and `idx_mhr_indicators`, and `EXPLAIN` verifies index usage (`type = ref` on `idx_students_gender_year` and `idx_mhr_indicators`; `type = eq_ref` on `uq_mhr_student`).

---

## Project Results, Limitations & Future Improvements

- **Verified Project Results:** All 13 SQL scripts executed cleanly on MySQL `8.0.46` with 0 errors; `101` records imported with 0 orphaned foreign keys and 0 unlinked student responses. See [SQL_FINAL_VERIFICATION_REPORT.md](documentation/SQL_FINAL_VERIFICATION_REPORT.md) for full verification evidence.
- **Limitations:** Cross-sectional self-reported survey (`n = 101`) reflects descriptive associations within this specific respondent group only—not clinical diagnoses, causal relationships, or generalizations to all university students.
- **Future Improvements:** Add multi-wave longitudinal survey tables, incorporate validated severity scores if collected, and configure read-only analyst roles in MySQL.
