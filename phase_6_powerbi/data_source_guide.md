# Data Source & MySQL Connection Guide (Python + `mysql-connector-python`)

## 1. Connection Architecture
- **Database:** `student_mental_health_db` (MySQL Server `8.0.46`)
- **Driver:** `mysql-connector-python`
- **Credentials:** Loaded from environment variables (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`) via `python-dotenv`. Never hardcode credentials in `app.py`.

## 2. Read-Only Database Objects Queried
- **`vw_student_risk_classification`:** Supplies anonymized demographic, academic, binary indicator, `indicator_burden_score`, and `risk_category` columns (excluding `student_id`).
- **`raw_survey_responses`, `students`, `mental_health_responses`, `courses`, `cgpa_bands`:** Queried via `COUNT(*)` and `LEFT JOIN` orphan checks for the **Data Quality Analysis** page.

## 3. Preservation Rules
- No `INSERT`, `UPDATE`, `DELETE`, `DROP`, `TRUNCATE`, or `ALTER` statements are executed by the application.
- Missing `age` (`1` row) is preserved as `NULL`.
