# Phase 6 — Streamlit & Plotly Analytics Dashboard

**Live App:** https://studentmentalhealthanalysis-as9rpghu9avpq5k3rdhr9y.streamlit.app

An interactive **Python + Streamlit + Plotly** analytics dashboard built on the verified outputs of **Student Mental Health Analysis Using MySQL** (`student_mental_health_db`, `n = 101` respondents).

---

## 1. Dual Data-Source Modes (Privacy-First)
1. **Public Cloud Mode (Default on Streamlit Community Cloud):**
   - Reads anonymized, pre-aggregated cohort data from [data/aggregated_cohorts.csv](data/aggregated_cohorts.csv) and [data/data_quality_summary.json](data/data_quality_summary.json).
   - **Zero** database credentials, **zero** local MySQL exposure, and **zero** `student_id` or individual PII records.
2. **Local MySQL Mode (Optional when `.env` is configured):**
   - Connects read-only to local `student_mental_health_db` via `mysql-connector-python` using `DB_USER` and `DB_PASSWORD` from `.env`.

---

## 2. Dashboard Pages
1. **Overview** — Total students/responses (`101`), gender breakdown, indicator rates, and top 10 courses.
2. **Mental Health Analysis** — Depression (`34.65%`), anxiety (`33.66%`), panic attacks (`32.67%`), and specialist treatment (`5.94%`) by gender and marital status.
3. **Academic Performance Analysis** — CGPA band breakdown (`band_order` sorted), study-year trends, and discipline-group counts.
4. **Risk Classification Analysis** — `Low` (`37`), `Medium` (`36`), and `High` (`28`) indicator burden categories.
5. **Data Quality Analysis** — Verified Phase 5 metrics (`raw_records = 101`, `missing_age = 1`, `orphans = 0`).

---

## 3. Local Setup & Testing
```powershell
cd phase_6_powerbi
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
streamlit run app.py
```
*(Without `.env`, it automatically runs in Public Cloud Mode using `data/aggregated_cohorts.csv`. To test Local MySQL Mode, copy `.env.example` to `.env` and set your read-only `SELECT`-only MySQL user credentials.)*

---

## 4. Deploy to Streamlit Community Cloud (Free Public URL)
1. Push your repository to GitHub (`https://github.com/SAIVINAY983/student_mental_health_analysis`).
2. Go to [share.streamlit.io](https://share.streamlit.io) and sign in with GitHub.
3. Click **New app** and configure:
   - **Repository:** `SAIVINAY983/student_mental_health_analysis`
   - **Branch:** `main`
   - **Main file path:** `phase_6_powerbi/app.py`
4. Click **Deploy** — no secrets or MySQL credentials are needed because Public Cloud Mode uses the verified, anonymized `data/aggregated_cohorts.csv` snapshot.
