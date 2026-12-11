# Streamlit + Plotly Dashboard Design Specification

## 1. Layout & Navigation
- **Sidebar:** Radio navigation across 5 pages + interactive multiselect cohort filters (`gender`, `study_year`, `cgpa_range`, `discipline_group`).
- **Anonymity & Disclaimers:** No `student_id` or PII is rendered; every view displays the `n = 101` descriptive-only / non-clinical scope note.

## 2. Page-by-Page Visuals
1. **Overview:** 4 KPI cards (`Total Students`, `Total Responses`, `Any Indicator Reported`, `Specialist Treatment`), Gender Donut Chart (`plotly.express.pie`), Overall Indicators Bar Chart, Top 10 Courses Horizontal Bar Chart.
2. **Mental Health Analysis:** 4 indicator KPI cards + Grouped Bar Charts by Gender and Marital Status (`Married n = 16` noted).
3. **Academic Performance Analysis:** CGPA Band Grouped Bar Chart (sorted by `band_order`, noting `n <= 4` in lower 3 bands), Study-Year Grouped Bar Chart, Discipline-Group Horizontal Bar Chart.
4. **Risk Classification Analysis:** `Low` (`0`), `Medium` (`1`), `High` (`2–3`) Donut Chart, Specialist Treatment Rate by Risk Category Bar Chart, and summary table.
5. **Data Quality Analysis:** Phase 5 KPI metrics (`Raw Records: 101`, `Students: 101`, `Responses: 101`, `Missing Age: 1`) and Pass/Pass-with-Notes audit table.
