# Student Mental Health Analysis Using MySQL

An end-to-end **MySQL 8.0+** relational database engineering, data quality, and analytics portfolio project—extended with a **Node.js + Express + React** web dashboard and a **Python + Streamlit + Plotly** analytics module.

---

## Table of Contents
- [Project Overview & Objectives](#project-overview--objectives)
- [Technology Stack](#technology-stack)
- [Database Architecture (`student_mental_health_db`)](#database-architecture-student_mental_health_db)
- [Project Phases](#project-phases)
- [Folder Structure](#folder-structure)
- [Verified Analytical Findings (`n = 101`)](#verified-analytical-findings-n--101)
- [Sample SQL Queries](#sample-sql-queries)
- [Setup & Execution in MySQL Workbench](#setup--execution-in-mysql-workbench)
- [Deployment, Security & Roadmap](#deployment-security--roadmap)

---

## Project Overview & Objectives
Raw survey exports often contain inconsistent casing, trailing whitespace, mixed date formats, and missing values. This project demonstrates how to:
- Preserve the unmodified Kaggle survey CSV (`dataset/original_dataset.csv`, `101` rows, `11` columns).
- Audit and standardize raw data in SQL (`NULLIF`, `TRIM`, `STR_TO_DATE`, `COLLATE utf8mb4_bin`, `CASE`).
- Model responses in a **5-table 3NF schema** with PK, FK, `UNIQUE`, `NOT NULL`, `ENUM`, and `CHECK` constraints.
- Answer analytical questions using joins, subqueries, CTEs, window functions, views, stored procedures, and `EXPLAIN`-verified indexes.
- Validate data quality across all tables using read-only SQL checks (`phase_5_data_quality/`).

---

## Technology Stack
- **Database:** MySQL Server `8.0.46`, SQL (DDL, DML, DQL, TCL, Views, Stored Procedures), MySQL Workbench
- **Full-Stack Web App (`student-mental-health-dashboard/`):** Node.js, Express.js, `mysql2`, React, Vite, Tailwind CSS, Recharts
- **Python Analytics (`phase_6_powerbi/`):** Python, Streamlit, Plotly, `mysql-connector-python`
- **Version Control & Docs:** Git, GitHub, Markdown

---

## Database Architecture (`student_mental_health_db`)
1. **`raw_survey_responses`** (`101` rows) — Staging table preserving raw CSV strings for auditing.
2. **`courses`** (`37` rows) — Standardized course names mapped to `10` `discipline_group`s.
3. **`cgpa_bands`** (`5` rows) — Ordered CGPA intervals (`0 - 1.99` to `3.50 - 4.00`) with `band_order`.
4. **`students`** (`101` rows) — Cleaned demographics and academic profiles (`1` missing `age` preserved as `NULL`).
5. **`mental_health_responses`** (`101` rows) — 1:1 binary indicators (`has_depression`, `has_anxiety`, `has_panic_attack`, `sought_specialist_treatment`).

![ER Diagram](documentation/ER_Diagram.png)

For full schema details, see [database_design.md](documentation/database_design.md) and [data_dictionary.md](documentation/data_dictionary.md).

---

## Project Phases

| Phase | Scope | Status |
|---|---|---|
| **Phases 1–2** | Dataset inspection, 3NF design, ER diagram, core SQL (`01`–`13`), docs & verification | **COMPLETED** |
| **Phase 3** | Full-stack React + Express + `mysql2` read-only analytics dashboard | **COMPLETED** |
| **Phase 4** | Risk classification view (`vw_student_risk_classification`), window functions, `idx_courses_discipline`, 3 stored procedures | **COMPLETED** |
| **Phase 5** | Read-only Data Quality & Validation suite (`6` scripts, all `PASS` / `PASS_WITH_NOTES`) | **COMPLETED** |
| **Phase 6** | Streamlit + Plotly dashboard (`phase_6_powerbi/app.py`) with anonymized aggregated snapshot for Streamlit Community Cloud | **DEPLOYMENT READY** *(pending live deploy)* |
| **Phase 7** | Deployment readiness, security audit & GitHub portfolio docs | **COMPLETED** |

---

## Folder Structure

```text
Student_Mental_Health_Analysis/
├── .gitignore
├── README.md
├── DEPLOYMENT.md
├── SECURITY.md
├── CONTRIBUTING.md
├── RESUME_PROJECT_DESCRIPTION.md
├── dataset/
│   └── original_dataset.csv
├── sql/                          # Core Phase 1-2 SQL scripts (01 to 13)
├── documentation/                # ER diagram, data dictionary, findings & verification report
├── phase_4_enhancements/         # Risk classification view, window functions, optimization, procedures
├── phase_5_data_quality/         # Read-only NULL, duplicate, orphan, domain & consistency checks
├── phase_6_powerbi/              # Streamlit + Plotly analytics app & guides (pending local runtime test)
└── student-mental-health-dashboard/  # Full-stack Express + React + Recharts dashboard
```

---

## Verified Analytical Findings (`n = 101`)
*(Descriptive associations from `student_mental_health_db` on MySQL `8.0.46`; full tables in [analytical_findings.md](documentation/analytical_findings.md).)*

- **Overall Prevalence:** `34.65%` (`35/101`) reported Depression, `33.66%` (`34/101`) Anxiety, `32.67%` (`33/101`) Panic Attacks, and `63.37%` (`64/101`) at least one indicator.
- **Risk Classification (`vw_student_risk_classification`):** `Low` (`0` indicators) = `37` (`36.63%`), `Medium` (`1` indicator) = `36` (`35.64%`), `High` (`2–3` indicators) = `28` (`27.72%`).
- **Treatment-Seeking Gap:** Only `6` students (`5.94%`) sought specialist treatment—all `6` in the `High` risk category (`21.43%` of `High`, `0.00%` in `Low` and `Medium`).
- **Data Quality (Phase 5):** `101` raw = `101` students = `101` responses; `1` missing `age` (`0.99%`, preserved as `NULL`); `0` duplicates; `0` orphans.

---

## Sample SQL Queries

```sql
-- Risk category & treatment rate using vw_student_risk_classification
SELECT
    risk_category,
    COUNT(*) AS student_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_students,
    SUM(sought_specialist_treatment) AS sought_treatment_count
FROM vw_student_risk_classification
GROUP BY risk_category
ORDER BY FIELD(risk_category, 'Low', 'Medium', 'High');
```

---

## Setup & Execution in MySQL Workbench
1. Open **MySQL Workbench** and connect to your local MySQL 8.0 instance.
2. Execute `sql/01_create_database.sql` through `sql/13_indexes_optimization.sql` in exact numerical order.
3. Optionally execute `phase_4_enhancements/01`–`05` and `phase_5_data_quality/01`–`06`.
4. See [DEPLOYMENT.md](DEPLOYMENT.md) for least-privilege read-only user setup and running the React/Express or Streamlit dashboards.

---

## Deployment, Security & Roadmap
- **Security:** See [SECURITY.md](SECURITY.md). `.env` files, `node_modules/`, and local configs are excluded via [.gitignore](.gitignore).
- **Limitations:** Small cross-sectional sample (`n = 101`); descriptive associations only (no clinical diagnoses); `study_hours` and `sleep_duration` are not present in the source CSV.
- **Roadmap:** Local Streamlit runtime verification (`phase_6_powerbi/app.py`) and optional cloud MySQL + API deployment.
