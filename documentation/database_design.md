# Database Design & Data Quality Report

## 1. Phase 1: Dataset Inspection & Data Quality Report

- **Source File:** `dataset/original_dataset.csv` (preserved unmodified)
- **Record Count:** 101 survey responses (header + 101 data rows)
- **Column Count:** 11 columns

### 1.1 Raw Columns & Observed Values

| # | Raw CSV Column | Null / Empty | Distinct Raw Values | Observed Data Quality Issues |
|---|---|---:|---:|---|
| 1 | `Timestamp` | 0 | 92 | Mixed date/time formats: `M/D/YYYY H:MM` (rows 2–79, e.g., `8/7/2020 12:02`) vs `DD/MM/YYYY HH:MM:SS` (rows 80–102, e.g., `13/07/2020 10:07:32`). All represent July 2020 (`DD/MM/YYYY` day-first order: 8 Jul, 9 Jul, 13 Jul, 18 Jul). Nine timestamps appear more than once (e.g., `8/7/2020 12:39` appears 3 times) for distinct respondents. |
| 2 | `Choose your gender` | 0 | 2 | Clean (`Female`: 75, `Male`: 26). |
| 3 | `Age` | 1 | 8 (incl. empty) | 1 missing value on CSV line 45 (`Male, , BIT, year 1, 0 - 1.99`). Observed ages range from 18 to 24. |
| 4 | `What is your course?` | 0 | 49 raw / 42 case-insensitive | Trailing whitespace (`Accounting `, `Communication `, `Fiqh fatwa `, `Human Sciences `, `Nursing `, `Pendidikan Islam `, `Usuluddin `), inconsistent casing (`KOE`/`koe`/`Koe`, `BENL`/`Benl`, `KIRKHS`/`Kirkhs`, `Psychology`/`psychology`, `Pendidikan islam`/`Pendidikan Islam `), abbreviations/synonyms (`Engineering`/`Engine`/`engin`, `Law`/`Laws`, `Islamic education`/`Islamic Education`/`Pendidikan islam`), and typo (`Mathemathics`). |
| 5 | `Your current year of Study` | 0 | 7 raw / 4 case-insensitive | Mixed casing (`year 1` vs `Year 1`, `year 2` vs `Year 2`, `year 3` vs `Year 3`, `year 4`). |
| 6 | `What is your CGPA?` | 0 | 6 | Trailing space on 1 record (`'3.50 - 4.00 '` vs `'3.50 - 4.00'`). Five true bands: `0 - 1.99` (4), `2.00 - 2.49` (2), `2.50 - 2.99` (4), `3.00 - 3.49` (43), `3.50 - 4.00` (48). |
| 7 | `Marital status` | 0 | 2 | Clean (`No`: 85, `Yes`: 16). |
| 8 | `Do you have Depression?` | 0 | 2 | Clean (`No`: 66, `Yes`: 35). |
| 9 | `Do you have Anxiety?` | 0 | 2 | Clean (`No`: 67, `Yes`: 34). |
| 10 | `Do you have Panic attack?` | 0 | 2 | Clean (`No`: 68, `Yes`: 33). |
| 11 | `Did you seek any specialist for a treatment?` | 0 | 2 | Clean (`No`: 95, `Yes`: 6). |

### 1.2 Duplicate Check
- **Exact full-row duplicates:** 0
- **Duplicates ignoring `Timestamp`:** 0

### 1.3 Scope Alignment Note
The original dataset contains demographics, academic context (course, year of study, CGPA band), and four binary mental health / treatment-seeking indicators. Columns such as sleep duration, study hours, financial stress, and numeric academic pressure ratings are **not present** in `original_dataset.csv` and are therefore not fabricated in the schema.

---

## 2. Phase 2: Database Architecture (`student_mental_health_db`)

### 2.1 Normalization & Design Rationale (3NF)
The database is normalized to **Third Normal Form (3NF)** without overengineering:
1. **`raw_survey_responses`** *(Staging Table)*: Stores the unmodified CSV text fields alongside `raw_id` so raw imports can be audited, validated, and cleaned purely in SQL before populating the normalized tables.
2. **`courses`** *(Dimension / Lookup Table)*: Extracts repeating course names and maps each standardized course to a `discipline_group`. Eliminates update anomalies and resolves the 49 raw spelling/casing/whitespace variants.
3. **`cgpa_bands`** *(Dimension / Lookup Table)*: Normalizes the 5 CGPA range strings into a lookup table with `min_cgpa`, `max_cgpa`, and `band_order` so queries can sort and filter CGPA bands numerically without string hacks.
4. **`students`** *(Core Entity Table)*: Stores each respondent's standardized demographics and academic attributes (`survey_timestamp`, `gender`, `age`, `marital_status`, `course_id`, `study_year`, `cgpa_band_id`).
5. **`mental_health_responses`** *(Dependent Fact Table)*: Stores the four binary self-reported mental health indicators (`has_depression`, `has_anxiety`, `has_panic_attack`, `sought_specialist_treatment`) in a 1-to-1 relationship with `students` (`UNIQUE` FK on `student_id`).

### 2.2 Entity-Relationship Diagram

```mermaid
erDiagram
    courses ||--o{ students : "enrolled in"
    cgpa_bands ||--o{ students : "achieves"
    students ||--|| mental_health_responses : "reports"

    courses {
        INT course_id PK
        VARCHAR(100) course_name UK
        VARCHAR(60) discipline_group
    }

    cgpa_bands {
        TINYINT cgpa_band_id PK
        VARCHAR(20) cgpa_range UK
        DECIMAL(3_2) min_cgpa
        DECIMAL(3_2) max_cgpa
        TINYINT band_order UK
    }

    students {
        INT student_id PK
        DATETIME survey_timestamp
        ENUM gender
        TINYINT age
        TINYINT marital_status
        INT course_id FK
        TINYINT study_year
        TINYINT cgpa_band_id FK
    }

    mental_health_responses {
        INT response_id PK
        INT student_id UK, FK
        TINYINT has_depression
        TINYINT has_anxiety
        TINYINT has_panic_attack
        TINYINT sought_specialist_treatment
    }

    raw_survey_responses {
        INT raw_id PK
        VARCHAR(30) raw_timestamp
        VARCHAR(20) raw_gender
        VARCHAR(10) raw_age
        VARCHAR(100) raw_course
        VARCHAR(20) raw_study_year
        VARCHAR(30) raw_cgpa
        VARCHAR(10) raw_marital_status
        VARCHAR(10) raw_depression
        VARCHAR(10) raw_anxiety
        VARCHAR(10) raw_panic_attack
        VARCHAR(10) raw_specialist_treatment
    }
```

### 2.3 Table Relationships Summary
- `courses (1) ──< (N) students`: A course can have many students; each student belongs to one standardized course (`RESTRICT` on delete).
- `cgpa_bands (1) ──< (N) students`: A CGPA band can have many students; each student belongs to one CGPA band (`RESTRICT` on delete).
- `students (1) ──── (1) mental_health_responses`: Each student has one mental health response record (`UNIQUE` constraint on `student_id`, `CASCADE` on delete).
- `raw_survey_responses`: Independent staging table used during ETL / SQL data cleaning.
