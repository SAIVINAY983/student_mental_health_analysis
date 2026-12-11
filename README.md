# Student Mental Health Analysis Using MySQL

![MySQL](https://img.shields.io/badge/MySQL-8.0.46-4479A1?style=flat-square&logo=mysql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.13-3776AB?style=flat-square&logo=python&logoColor=white)
![Streamlit](https://img.shields.io/badge/Streamlit-Dashboard-FF4B4B?style=flat-square&logo=streamlit&logoColor=white)
![Plotly](https://img.shields.io/badge/Plotly-Visualizations-3F4F75?style=flat-square&logo=plotly&logoColor=white)

## Live Interactive Dashboard

**[View Live Dashboard](https://studentmentalhealthanalysis-as9rpghu9avpq5k3rdhr9y.streamlit.app)**

> Hosted on **Streamlit Community Cloud** using an anonymized, pre-aggregated dataset (`n = 101` respondents) verified against `student_mental_health_db` on MySQL `8.0.46`.

---

## Table of Contents
- [Project Overview](#project-overview)
- [Problem Statement & Objectives](#problem-statement--objectives)
- [Technologies Used](#technologies-used)
- [Project Phases](#project-phases)
- [Technical Details & Database Architecture](#technical-details--database-architecture)
- [Verified Results & Analytical Findings](#verified-results--analytical-findings)
- [Repository Structure](#repository-structure)
- [Setup & Execution Instructions](#setup--execution-instructions)
- [Deployment Information](#deployment-information)
- [Privacy & Limitations](#privacy--limitations)
- [Future Enhancements](#future-enhancements)
- [Author](#author)

---

## Project Overview
**Student Mental Health Analysis Using MySQL** is an end-to-end relational database engineering, SQL analytics, data quality validation, and interactive visualization project built on a real-world Kaggle student mental health survey (`101` student records, `11` original columns).

The project transforms raw, inconsistent survey responses into a **Third Normal Form (3NF)** MySQL database (`student_mental_health_db`), validates data integrity with read-only SQL checks, and presents descriptive insights through a live **Streamlit + Plotly** analytics dashboard.

---

## Problem Statement & Objectives
Raw survey exports often suffer from inconsistent casing, trailing whitespace, mixed date formats, and missing values in flat-file form. This project addresses those challenges by:
1. Preserving the unmodified raw CSV (`dataset/original_dataset.csv`).
2. Auditing and standardizing messy text fields in SQL (`NULLIF`, `TRIM`, `STR_TO_DATE`, `COLLATE utf8mb4_bin`, `CASE`).
3. Modeling the data into a normalized **5-table 3NF schema** with strong referential and domain constraints.
4. Delivering reproducible SQL analytics (CTEs, window functions, views, stored procedures, and `EXPLAIN`-verified indexes).
5. Validating completeness, uniqueness, and cross-table consistency (`phase_5_data_quality/`).
6. Publishing an anonymized, privacy-safe interactive dashboard for portfolio evaluation.

---

## Technologies Used
- **Database & Querying:** MySQL Server `8.0.46`, SQL (DDL, DML, DQL, TCL, Views, Stored Procedures), MySQL Workbench
- **Interactive Dashboard:** Python, Streamlit, Plotly, `mysql-connector-python`, `pandas`
- **Additional Full-Stack Module (`student-mental-health-dashboard/`):** Node.js, Express.js, `mysql2`, React, Vite, Tailwind CSS, Recharts
- **Version Control & Documentation:** Git, GitHub, Markdown

---

## Project Phases

| Phase | Description | Status |
|---|---|---|
| **Phase 1: Database Design** | Dataset inspection, 3NF normalization, ER diagram (`documentation/ER_Diagram.png`), and schema DDL | **Completed** |
| **Phase 2: Data Preparation** | SQL-based data cleaning (`03_data_cleaning.sql`) and transactional ETL (`04_data_import.sql`) | **Completed** |
| **Phase 3: SQL Data Analysis** | Foundational, intermediate, join, and subquery scripts (`05`–`08`) | **Completed** |
| **Phase 4: Advanced SQL Analytics** | CTEs, window functions, `vw_student_risk_classification`, `idx_courses_discipline`, and stored procedures | **Completed** |
| **Phase 5: Data Quality and Validation** | 6 read-only validation scripts auditing NULLs, duplicates, orphans, domains, and cross-table consistency | **Completed** |
| **Phase 6: Interactive Analytics Dashboard using Streamlit and Plotly** | 5-page Streamlit + Plotly dashboard (`phase_6_powerbi/app.py`) deployed online | **Live** |
| **Phase 7: Deployment Preparation and GitHub Portfolio** | Security audit, `.gitignore`, `DEPLOYMENT.md`, `SECURITY.md`, `CONTRIBUTING.md`, and portfolio README | **Completed** |

---

## Technical Details & Database Architecture

### 1. Five-Table 3NF Schema (`student_mental_health_db`)
1. `raw_survey_responses` (`101` rows) — Staging table preserving original CSV strings for auditing.
2. `courses` (`37` rows) — Standardized course names mapped to `10` broad `discipline_group`s.
3. `cgpa_bands` (`5` rows) — Ordered CGPA intervals (`0 - 1.99` to `3.50 - 4.00`) with `band_order`.
4. `students` (`101` rows) — Cleaned respondent demographics and academic attributes (`PRIMARY KEY`, `FOREIGN KEY`, `ENUM`, `NOT NULL`, `CHECK`).
5. `mental_health_responses` (`101` rows) — 1-to-1 binary indicators (`has_depression`, `has_anxiety`, `has_panic_attack`, `sought_specialist_treatment`).

![ER Diagram](documentation/ER_Diagram.png)

### 2. Views, Stored Procedures, Window Functions & Optimization
- **4 Analytical Views:** `vw_student_mental_health_profile`, `vw_cgpa_mental_health_summary`, `vw_discipline_summary`, `vw_student_risk_classification`
- **5 Stored Procedures:** `sp_get_summary_by_study_year`, `sp_get_course_mental_health_report`, `sp_course_mental_health_summary`, `sp_risk_category_summary`, `sp_cgpa_band_analysis`
- **Window Functions:** `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, `PARTITION BY`, cumulative `SUM() OVER`
- **Indexing & Query Plans:** Secondary indexes (`idx_students_gender_year`, `idx_students_timestamp`, `idx_mhr_indicators`, `idx_courses_discipline`) verified with `SHOW INDEX` and `EXPLAIN` (`type = ref` / `eq_ref`)
- **Data Validation:** Read-only `NULL`, blank-string, `GROUP BY ... HAVING`, `LEFT JOIN` orphan, domain/range, and raw-to-normalized reconciliation checks
- **Dashboard Features (`phase_6_powerbi/app.py`):** 5 interactive pages (*Overview*, *Mental Health Analysis*, *Academic Performance Analysis*, *Risk Classification Analysis*, *Data Quality Analysis*) with Plotly charts and sidebar cohort filters

---

## Verified Results & Analytical Findings

All metrics below are directly verified on **MySQL `8.0.46`** (see [analytical_findings.md](documentation/analytical_findings.md) and [SQL_FINAL_VERIFICATION_REPORT.md](documentation/SQL_FINAL_VERIFICATION_REPORT.md)):

- **Record Counts:** `101` student records, `101` mental health response records, `37` standardized courses, `5` CGPA bands.
- **Data Quality:** `1` missing age value retained as `NULL` (`0.99%`), `0` duplicate student profiles, `0` orphaned student-response records.
- **Overall Indicator Prevalence:** Depression `34.65%` (`35/101`), Anxiety `33.66%` (`34/101`), Panic Attacks `32.67%` (`33/101`), Any Indicator `63.37%` (`64/101`).
- **Risk Classification (`vw_student_risk_classification`):**
  - **Low Risk (`0` indicators):** `37` (`36.63%`) — `0` sought specialist treatment
  - **Medium Risk (`1` indicator):** `36` (`35.64%`) — `0` sought specialist treatment
  - **High Risk (`2–3` indicators):** `28` (`27.72%`) — `6` sought specialist treatment (`21.43%`)

---

## Repository Structure

```text
Student_Mental_Health_Analysis/
├── .gitignore
├── CONTRIBUTING.md
├── DEPLOYMENT.md
├── README.md
├── RESUME_PROJECT_DESCRIPTION.md
├── SECURITY.md
├── dataset/
│   └── original_dataset.csv
├── documentation/
│   ├── ER_Diagram.png
│   ├── SQL_FINAL_VERIFICATION_REPORT.md
│   ├── Student_Mental_Health_Analysis_Documentation.md
│   ├── analytical_findings.md
│   ├── data_dictionary.md
│   └── database_design.md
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
├── phase_4_enhancements/
│   ├── 01_risk_classification.sql
│   ├── 02_advanced_analytics.sql
│   ├── 03_window_functions.sql
│   ├── 04_performance_optimization.sql
│   ├── 05_stored_procedures.sql
│   └── README.md
├── phase_5_data_quality/
│   ├── 01_null_validation.sql
│   ├── 02_duplicate_detection.sql
│   ├── 03_referential_integrity.sql
│   ├── 04_domain_validation.sql
│   ├── 05_cross_table_consistency.sql
│   ├── 06_data_quality_summary.sql
│   └── README.md
├── phase_6_powerbi/
│   ├── .streamlit/config.toml
│   ├── data/
│   ├── .env.example
│   ├── README.md
│   ├── app.py
│   ├── dashboard_design.md
│   ├── data_source_guide.md
│   ├── requirements.txt
│   └── testing_checklist.md
└── student-mental-health-dashboard/
    ├── .gitignore
    ├── README.md
    ├── backend/
    └── frontend/
```

---

## Setup & Execution Instructions

### 1. Clone the Repository
```bash
git clone https://github.com/SAIVINAY983/student_mental_health_analysis.git
cd student_mental_health_analysis
```

### 2. Install MySQL Server & MySQL Workbench
Install **MySQL Server 8.0+** and **MySQL Workbench** (or use the `mysql` CLI).

### 3. Restore the Database in Exact Execution Order
Open MySQL Workbench, connect to your local MySQL 8.0 instance, and execute:
1. `sql/01_create_database.sql` through `sql/13_indexes_optimization.sql` in numerical order (`01` → `13`).
2. `phase_4_enhancements/01_risk_classification.sql` through `05_stored_procedures.sql`.
3. `phase_5_data_quality/01_null_validation.sql` through `06_data_quality_summary.sql`.

### 4. Run the Streamlit Dashboard Locally
```powershell
cd phase_6_powerbi
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
streamlit run app.py
```
*(By default, `app.py` runs using the anonymized aggregated snapshot in `phase_6_powerbi/data/`. To query your local MySQL server instead, copy `phase_6_powerbi/.env.example` to `.env` with a least-privilege `SELECT`-only MySQL user.)*

---

## Deployment Information
- **Live Streamlit Dashboard:** https://studentmentalhealthanalysis-as9rpghu9avpq5k3rdhr9y.streamlit.app
- **GitHub Repository:** https://github.com/SAIVINAY983/student_mental_health_analysis
- **Deployment Platform:** Streamlit Community Cloud (Main file path: `phase_6_powerbi/app.py`)
- **Environment & Security:** Public deployment requires **no database credentials**—it reads `phase_6_powerbi/data/aggregated_cohorts.csv` and `data_quality_summary.json` rather than exposing a local MySQL server. `.env` files and `node_modules/` are excluded via [.gitignore](.gitignore). See [DEPLOYMENT.md](DEPLOYMENT.md) and [SECURITY.md](SECURITY.md).

---

## Privacy & Limitations
- **Sample Size:** The dataset contains only `101` survey records; findings represent sample-level descriptive insights only.
- **Non-Diagnostic & Non-Causal:** Risk categories (`Low`, `Medium`, `High`) reflect self-reported indicator counts (`0`–`3`) and are **not** medical diagnoses; no causal conclusions are established.
- **Privacy:** Individual student identifiers (`student_id`) are never displayed in public dashboard visuals.
- **Unavailable Variables:** Fields such as `study_hours` and `sleep_duration` do **not** exist in the source dataset and are not fabricated.

---

## Future Enhancements
- Build an interactive **Power BI Desktop (`.pbix`)** report as a future BI enhancement.
- Expand with multi-wave longitudinal survey data if collected.
- Optionally host a managed cloud MySQL instance with TLS/SSL for live cloud querying.

---

## Author
**Sai Vinay**  
GitHub: [@SAIVINAY983](https://github.com/SAIVINAY983)
