# Deployment & Local Setup Guide

This document explains how to restore `student_mental_health_db` locally on MySQL 8.0+, configure least-privilege read-only access for dashboards, and plan future cloud deployment.

> **Current Status:** Documentation and local setup scripts are complete. The database is hosted locally on **MySQL Server 8.0.46**; no cloud infrastructure has been provisioned.

---

## 1. Local MySQL 8.0 Database Setup & Restoration

### Prerequisites
- **MySQL Server 8.0+** and **MySQL Workbench** (or `mysql` CLI)
- Unmodified source dataset: `dataset/original_dataset.csv` (`101` rows, `11` columns)

### Restore from Approved SQL Scripts (Exact Order)
1. `sql/01_create_database.sql` — Creates `student_mental_health_db` (`utf8mb4`)
2. `sql/02_create_tables.sql` — Creates the 5 normalized 3NF tables and constraints
3. `sql/03_data_cleaning.sql` — Loads all `101` verbatim rows into `raw_survey_responses` and audits quality
4. `sql/04_data_import.sql` — Seeds `cgpa_bands` (`5`) and `courses` (`37`), then transactionally loads `students` (`101`) and `mental_health_responses` (`101`)
5. `sql/05_basic_queries.sql` through `sql/10_window_functions.sql` — Analytical verification queries
6. `sql/11_views.sql` — Creates `vw_student_mental_health_profile`, `vw_discipline_summary`, `vw_cgpa_mental_health_summary`
7. `sql/12_stored_procedures.sql` — Creates `sp_get_summary_by_study_year` and `sp_get_course_mental_health_report`
8. `sql/13_indexes_optimization.sql` — Creates secondary indexes and runs `EXPLAIN`
9. *(Optional Phase 4)* `phase_4_enhancements/01`–`05` — Creates `vw_student_risk_classification`, `idx_courses_discipline`, and 3 additional stored procedures
10. *(Optional Phase 5)* `phase_5_data_quality/01`–`06` — Runs read-only data quality validation checks

---

## 2. Read-Only Dashboard Account Setup (Least Privilege)
Never use MySQL `root` credentials in application `.env` files or BI tools. Create a dedicated `SELECT`-only account:

```sql
CREATE USER IF NOT EXISTS 'dashboard_reader'@'127.0.0.1'
IDENTIFIED BY 'ReplaceWithStrongPassword';

GRANT SELECT ON student_mental_health_db.*
TO 'dashboard_reader'@'127.0.0.1';

FLUSH PRIVILEGES;
```

---

## 3. Running the Application Dashboards Locally

### Option A: React + Express Full-Stack Dashboard (`student-mental-health-dashboard/`)
1. `cd student-mental-health-dashboard/backend && npm install && cp .env.example .env`
2. Set `DB_HOST=127.0.0.1`, `DB_USER=dashboard_reader`, `DB_PASSWORD`, and `DB_NAME=student_mental_health_db` in `backend/.env`.
3. Run `npm run dev` (API on `http://localhost:5000`).
4. In a second terminal: `cd student-mental-health-dashboard/frontend && npm install && npm run dev` (UI on `http://localhost:5173`).

### Option B: Python + Streamlit + Plotly Dashboard (`phase_6_powerbi/`)
1. **Public Cloud Mode (Default — no MySQL credentials needed):**
   ```powershell
   cd phase_6_powerbi
   pip install -r requirements.txt
   streamlit run app.py
   ```
   Reads anonymized, pre-aggregated cohort data from `phase_6_powerbi/data/aggregated_cohorts.csv` and `data_quality_summary.json` (exported and verified from MySQL `8.0.46`).
2. **Optional Local MySQL Mode:** Copy `phase_6_powerbi/.env.example` to `.env` with a `SELECT`-only MySQL user.

---

## 4. Streamlit Community Cloud Deployment (Public Portfolio URL)
1. Push the repository to GitHub (`SAIVINAY983/student_mental_health_analysis`, branch `main`).
2. Open [share.streamlit.io](https://share.streamlit.io) → **New app**.
3. Set **Main file path** to `phase_6_powerbi/app.py` and click **Deploy**.
4. **No database secrets required:** The public app does not connect to your local MySQL server and contains zero identifiable student records.

---

## 5. Limitations of Local Database Access & Future Cloud Options
- **Local Limitation:** `127.0.0.1:3306` is only reachable on the local machine; external viewers cannot access live queries without hosting MySQL remotely.
- **Future Cloud Options (Not Yet Provisioned):**
  - **Managed MySQL:** Railway, AWS RDS for MySQL, Azure Database for MySQL, or Aiven (enable TLS/SSL and restrict IP/VPC access).
  - **Backend / Streamlit Hosting:** Render, Railway, or Streamlit Community Cloud (storing `DB_*` secrets in platform environment variables).
