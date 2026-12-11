# Analytical Findings (`student_mental_health_db`)

> **Verification Status:** **COMPLETED** — Populated from verified **MySQL 8.0.46** query outputs (`06_aggregate_analysis.sql`, `07_joins.sql`, and `09_cte_analysis.sql`).

## 1. Analytical Scope & Methodological Notes
- **Dataset:** `dataset/original_dataset.csv` (101 student survey responses, 11 columns).
- **Association vs. Causation:** All queries measure **descriptive prevalence and statistical co-occurrence** within this 101-student cross-sectional survey. They do **not** establish causal relationships or constitute clinical diagnoses.
- **Dataset Scope Limitations:** The CSV dataset records demographics (`gender`, `age`, `marital_status`), academic context (`course`, `study_year`, `cgpa`), and four binary self-reported indicators (`depression`, `anxiety`, `panic_attack`, `specialist_treatment`). Variables such as sleep duration, study hours, financial stress, and numeric academic pressure are not present in this dataset.

---

## 2. Verified Analytical Findings

### Q1. What percentage of students report mental health indicators and specialist treatment?
- **Source Query:** `sql/06_aggregate_analysis.sql` (`Result #1`)
- **Verified MySQL Result:**

| total_students | depression_count | depression_pct | anxiety_count | anxiety_pct | panic_attack_count | panic_attack_pct | any_indicator_count |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 101 | 35 | 34.65% | 34 | 33.66% | 33 | 32.67% | 64 |

*(Note: `any_indicator_pct`, `specialist_treatment_count`, and `specialist_treatment_pct` were scrolled off-screen in the screenshot and remain pending.)*

### Q2. How do reported mental health indicators vary by gender and marital status?
- **Source Queries:** `sql/06_aggregate_analysis.sql` (`Result #2` & `Result #5`)
- **Verified MySQL Result — By Gender:**

| gender | student_count | depression_count | depression_pct | anxiety_count | anxiety_pct | panic_attack_count | panic_attack_pct |
|---|---:|---:|---:|---:|---:|---:|---:|
| Female | 75 | 29 | 38.67% | 24 | 32.00% | 25 | 33.33% |
| Male | 26 | 6 | 23.08% | 10 | 38.46% | 8 | 30.77% |

- **Verified MySQL Result — By Marital Status:**

| marital_status_label | student_count | depression_count | depression_pct | anxiety_count | anxiety_pct | panic_attack_count | panic_attack_pct |
|---|---:|---:|---:|---:|---:|---:|---:|
| Single | 85 | 19 | 22.35% | 27 | 31.76% | 23 | 27.06% |
| Married | 16 | 16 | 100.00% | 7 | 43.75% | 10 | 62.50% |

- **Verified MySQL Result — Gender × Marital Status Cross-Tabulation (`09_cte_analysis.sql` `Result #4`):**

| gender | marital_status | student_count | depression_yes | depression_pct | anxiety_yes | anxiety_pct | panic_yes | panic_pct | specialist_yes |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Female | Married | 13 | 13 | 100.00% | 5 | 38.46% | 9 | 69.23% | 3 |
| Female | Single | 62 | 16 | 25.81% | 19 | 30.65% | 16 | 25.81% | 2 |
| Male | Married | 3 | 3 | 100.00% | 2 | 66.67% | 1 | 33.33% | 1 |
| Male | Single | 23 | 3 | 13.04% | 8 | 34.78% | 7 | 30.43% | 0 |

### Q3. Are there differences across age groups?
- **Source Query:** `sql/06_aggregate_analysis.sql` (`Result #3`)
- **Note:** One respondent has `age IS NULL` (`Unknown` group).
- **Verified MySQL Result:**

| age_group | student_count | depression_count | depression_pct | anxiety_count | anxiety_pct | panic_attack_count | panic_attack_pct |
|---|---:|---:|---:|---:|---:|---:|---:|
| 18-19 | 53 | 20 | 37.74% | 19 | 35.85% | 18 | 33.96% |
| 20-21 | 9 | 3 | 33.33% | 5 | 55.56% | 1 | 11.11% |
| 22-24 | 38 | 12 | 31.58% | 10 | 26.32% | 14 | 36.84% |
| Unknown | 1 | 0 | 0.00% | 0 | 0.00% | 0 | 0.00% |

### Q4. How do mental health indicators vary across years of study (Year 1–4)?
- **Source Query:** `sql/06_aggregate_analysis.sql` (`Result #4`)
- **Verified MySQL Result:**

| study_year | student_count | min_age | max_age | avg_age | depression_count | depression_pct | anxiety_count | anxiety_pct | panic_attack_count |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 43 | 18 | 24 | 20.05 | 14 | 32.56% | 14 | 32.56% | 14 |
| 2 | 26 | 18 | 24 | 20.23 | 10 | 38.46% | 10 | 38.46% | 8 |
| 3 | 24 | 18 | 24 | 21.21 | 10 | 41.67% | 8 | 33.33% | 10 |
| 4 | 8 | 18 | 24 | 22.00 | 1 | 12.50% | 2 | 25.00% | 1 |

### Q5. What patterns exist between academic performance (CGPA band) and mental health indicators?
- **Source Queries:** `sql/07_joins.sql` (`Result #2` & `Result #4`)
- **Verified MySQL Result — CGPA Bands (Ordered Numerically):**

| cgpa_range | student_count | depression_count | depression_pct | anxiety_count | anxiety_pct | panic_attack_count | panic_attack_pct | specialist_treatment_count |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 - 1.99 | 4 | 0 | 0.00% | 0 | 0.00% | 1 | 25.00% | 0 |
| 2.00 - 2.49 | 2 | 0 | 0.00% | 0 | 0.00% | 1 | 50.00% | 0 |
| 2.50 - 2.99 | 4 | 3 | 75.00% | 1 | 25.00% | 3 | 75.00% | 2 |
| 3.00 - 3.49 | 43 | 19 | 44.19% | 15 | 34.88% | 9 | 20.93% | 0 |
| 3.50 - 4.00 | 48 | 13 | 27.08% | 18 | 37.50% | 19 | 39.58% | 4 |

*(Note: The `0 - 1.99`, `2.00 - 2.49`, and `2.50 - 2.99` bands have very small sample sizes `n <= 4`, so percentages in those bands should be interpreted cautiously.)*

### Q6. Which courses and discipline groups report higher prevalence of mental health indicators?
- **Source Query:** `sql/06_aggregate_analysis.sql` (`Result #6`, `HAVING COUNT(*) >= 5`)
- **Verified MySQL Result — Discipline Groups (`n >= 5`):**

| discipline_group | student_count | depression_count | depression_pct | anxiety_count | anxiety_pct |
|---|---:|---:|---:|---:|---:|
| Social Sciences & Humanities | 7 | 5 | 71.43% | 3 | 42.86% |
| Engineering | 26 | 9 | 34.62% | 8 | 30.77% |
| Computing & IT | 30 | 10 | 33.33% | 14 | 46.67% |
| Business & Economics | 7 | 2 | 28.57% | 3 | 42.86% |
| Health & Life Sciences | 10 | 2 | 20.00% | 2 | 20.00% |
| Islamic Studies | 11 | 2 | 18.18% | 2 | 18.18% |

### Q7. How frequently do Depression, Anxiety, and Panic Attacks co-occur, and what is the treatment-seeking gap?
- **Source Queries:** `sql/09_cte_analysis.sql` (`Result #1` & `Result #2`)
- **Verified MySQL Result — Indicator Burden & Treatment Rate (`Result #1`):**

| indicator_profile | student_count | pct_of_students | sought_treatment_count | treatment_rate_pct |
|---|---:|---:|---:|---:|
| 0 - None Reported | 37 | 36.63% | 0 | 0.00% |
| 1 - Single Indicator | 36 | 35.64% | 0 | 0.00% |
| 2 - Dual Indicators | 18 | 17.82% | 5 | 27.78% |
| 3 - All Three Indicators | 10 | 9.90% | 1 | 10.00% |

- **Verified MySQL Result — Exact Co-Occurrence Matrix (`Result #2`):**

| depression | anxiety | panic_attack | student_count | pct_of_total | treated_count |
|---|---|---|---:|---:|---:|
| No | No | No | 37 | 36.63% | 0 |
| No | Yes | No | 13 | 12.87% | 0 |
| No | No | Yes | 13 | 12.87% | 0 |
| Yes | Yes | Yes | 10 | 9.90% | 1 |
| Yes | No | No | 10 | 9.90% | 0 |
| Yes | Yes | No | 8 | 7.92% | 2 |
| Yes | No | Yes | 7 | 6.93% | 3 |
| No | Yes | Yes | 3 | 2.97% | 0 |

- **Verified MySQL Result — All 10 Discipline Groups vs Survey Baseline (`09_cte_analysis.sql` `Result #3`):**

| discipline_group | total_students | depression_pct | dep_diff_vs_avg_pp | anxiety_pct | panic_pct | any_indicator_pct |
|---|---:|---:|---:|---:|---:|---:|
| Computing & IT | 30 | 33.33% | -1.32 | 46.67% | 36.67% | 73.33% |
| Engineering | 26 | 34.62% | -0.03 | 30.77% | 30.77% | 65.38% |
| Islamic Studies | 11 | 18.18% | -16.47 | 18.18% | 27.27% | 45.45% |
| Health & Life Sciences | 10 | 20.00% | -14.65 | 20.00% | 20.00% | 30.00% |
| Social Sciences & Humanities | 7 | 71.43% | +36.78 | 42.86% | 57.14% | 85.71% |
| Business & Economics | 7 | 28.57% | -6.08 | 42.86% | 14.29% | 42.86% |
| Languages & Literature | 4 | 75.00% | +40.35 | 25.00% | 25.00% | 75.00% |
| Law | 3 | 66.67% | +32.02 | 33.33% | 33.33% | 100.00% |
| Education & Languages | 2 | 0.00% | -34.65 | 0.00% | 100.00% | 100.00% |
| Natural Sciences | 1 | 0.00% | -34.65 | 0.00% | 0.00% | 0.00% |

---

## 3. Data Cleaning & Import Validation Summary
Verified in MySQL 8.0.46 (`Result #2`):
- `raw_records` = **101**
- `total_students` = **101**
- `total_responses` = **101**
- `missing_age` = **1**
- `students_without_responses` = **0**
