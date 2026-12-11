# Phase 6 — Streamlit & Plotly Analytics Dashboard (`student_mental_health_db`)

An interactive **Python + Streamlit + Plotly** analytics dashboard connected read-only to **MySQL 8.0.46** (`student_mental_health_db`) via `mysql-connector-python`.

---

## 1. Dashboard Pages
1. **Overview** — Total students/responses, gender breakdown, indicator rates, and top 10 courses.
2. **Mental Health Analysis** — Depression, anxiety, panic attack, and specialist treatment rates by gender and marital status.
3. **Academic Performance Analysis** — CGPA band breakdown (`band_order` sorted), study-year trends, and discipline-group counts.
4. **Risk Classification Analysis** — `Low` (`0`), `Medium` (`1`), and `High` (`2–3`) indicator burden categories from `vw_student_risk_classification`.
5. **Data Quality Analysis** — Verified Phase 5 record counts, missing age (`1` / `0.99%`), and orphan checks (`0`).

---

## 2. Setup & Execution

### Step 1: Create a Least-Privilege Read-Only MySQL User
In MySQL Workbench (`root@localhost`), create a dedicated read-only account (do not assume any user already exists):
```sql
CREATE USER IF NOT EXISTS 'smh_streamlit_reader'@'127.0.0.1'
IDENTIFIED BY 'ChooseYourStrongPassword';

GRANT SELECT ON student_mental_health_db.*
TO 'smh_streamlit_reader'@'127.0.0.1';

FLUSH PRIVILEGES;
```

### Step 2: Configure Environment Variables
```bash
cd phase_6_powerbi
cp .env.example .env
```
Edit `.env` with your read-only `DB_USER` and `DB_PASSWORD` (never commit `.env` to GitHub).

### Step 3: Install Dependencies & Run Streamlit
```bash
pip install -r requirements.txt
streamlit run app.py
```

---

## 3. Troubleshooting
- **Missing `.env` values:** Ensure `.env` exists in `phase_6_powerbi/` with `DB_USER` and `DB_PASSWORD` set.
- **Access denied (`1045`):** Confirm `DB_HOST=127.0.0.1` matches `'smh_streamlit_reader'@'127.0.0.1'` and `GRANT SELECT` was executed.
- **Unknown database (`1049`):** Confirm `student_mental_health_db` was created in Phases 1–4.

---

## 4. Data Integrity & Scope Disclaimers
- **Read-Only Access:** Executes only `SELECT` queries against existing tables and `vw_student_risk_classification`.
- **Anonymity:** `student_id` is never displayed in dashboard visuals.
- **Limitations:** Contains `n = 101` respondents; does not support clinical diagnoses or causal claims; `study_hours` and `sleep_duration` are not present in this dataset.
