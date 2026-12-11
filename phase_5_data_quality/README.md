# Phase 5 — Data Quality and Validation (`student_mental_health_db`)

This folder contains **100% read-only SQL validation scripts** auditing NULLs, duplicates, referential integrity, domain/range constraints, and cross-table consistency across `student_mental_health_db`. No existing tables, views, scripts (`01`–`13` or Phase 4), or records are modified.

---

## 1. Validation Modules

| Script | Scope |
|---|---|
| `01_null_validation.sql` | NULL & blank-string counts and missing percentages across all 5 tables |
| `02_duplicate_detection.sql` | `GROUP BY` + `HAVING COUNT(*) > 1` checks on IDs, student profiles, and raw rows |
| `03_referential_integrity.sql` | `LEFT JOIN` orphan checks (`students` ↔ `mental_health_responses`, `courses`, `cgpa_bands`) |
| `04_domain_validation.sql` | Validates `age`, `study_year`, `cgpa_bands`, `gender`, `0/1` flags, and raw categorical variants |
| `05_cross_table_consistency.sql` | Reconciles `raw_survey_responses` (`101`) with `students` (`101`) and `mental_health_responses` (`101`) |
| `06_data_quality_summary.sql` | Consolidated Pass / Pass-with-Notes / Fail summary report |

---

## 2. Schema Scope & Limitations
- **`study_hours` and `sleep_duration`:** These columns **do not exist** in `student_mental_health_db` or `original_dataset.csv`, so they are documented as **N/A** rather than fabricated.
- **Missing `age` (`1` record, `0.99%`):** Preserved intentionally as `NULL` (not imputed).

---

## 3. Verified Data Quality Results (MySQL 8.0.46)

All 6 read-only validation scripts executed cleanly against `student_mental_health_db` (`0` errors, original record counts preserved):

| Quality Check | Metric Value | Status |
|---|---:|---|
| Total Raw Survey Records (`raw_survey_responses`) | 101 | **PASS** |
| Total Cleaned Student Records (`students`) | 101 | **PASS** |
| Total Mental Health Responses (`mental_health_responses`) | 101 | **PASS** |
| Missing Age Values (Preserved as `NULL`) | 1 (`0.99%`) | **PASS_WITH_NOTES** |
| Duplicate Student Profiles / IDs / Raw Rows | 0 | **PASS** |
| Orphan Students (Without Responses) | 0 | **PASS** |
| Orphan Responses (Without Students) | 0 | **PASS** |
| Invalid Course / CGPA References | 0 | **PASS** |
| Invalid Domain / Range Values (`age`, `study_year`, `cgpa_bands`, `0/1` flags) | 0 | **PASS** |
| Raw-to-Cleaned Field Mismatches (`05_cross_table_consistency.sql`) | 0 across all 101 rows | **PASS** |

### Raw Staging Audit Highlights (`04_domain_validation.sql`)
- `raw_cgpa_trailing_spaces`: `1`
- `raw_course_trailing_spaces`: `7`
- `raw_distinct_course_variants` (case-sensitive): `48` → standardized to `37` unique courses across `10` discipline groups
- `raw_study_year_case_variants`: `7` → standardized to `1`–`4`

### Recommendations
1. Enforce form-level numeric validation on `Age` at survey collection time to prevent missing values (`0.99%` missing).
2. Use dropdowns instead of free-text fields for `What is your course?` to eliminate trailing spaces, casing variants, and typos at ingestion.
