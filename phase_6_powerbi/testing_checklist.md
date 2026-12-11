# Phase 6 Streamlit Dashboard Testing Checklist

- [ ] Virtual environment created and `pip install -r requirements.txt` succeeded.
- [ ] Read-only MySQL user created (`GRANT SELECT ON student_mental_health_db.*`) and `.env` configured locally.
- [ ] `streamlit run app.py` launches cleanly without connection or SQL errors.
- [ ] **Overview:** Unfiltered metrics show `101` students, `101` responses, `64` (`63.37%`) any indicator, `6` (`5.94%`) specialist treatment.
- [ ] **Mental Health Analysis:** Depression (`35` / `34.65%`), Anxiety (`34` / `33.66%`), Panic Attack (`33` / `32.67%`).
- [ ] **Academic Performance Analysis:** CGPA bands sort `0 - 1.99` through `3.50 - 4.00` in ascending order.
- [ ] **Risk Classification Analysis:** `Low` (`37`), `Medium` (`36`), `High` (`28`, `21.43%` treatment rate).
- [ ] **Data Quality Analysis:** `raw_records = 101`, `missing_age = 1`, `orphan_students = 0`, `orphan_responses = 0`.
- [ ] Sidebar filters update charts dynamically and show a friendly warning when a filter combination yields 0 rows.
- [ ] No `student_id` PII or unavailable columns (`study_hours`, `sleep_duration`) appear anywhere.
