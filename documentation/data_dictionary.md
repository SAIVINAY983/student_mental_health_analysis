# Data Dictionary: `student_mental_health_db`

## 1. `courses`
| Column | Data Type | Constraints | Description |
|---|---|---|---|
| `course_id` | `INT` | `PRIMARY KEY AUTO_INCREMENT` | Surrogate primary key for standardized course |
| `course_name` | `VARCHAR(100)` | `NOT NULL, UNIQUE` | Standardized course/program name (e.g., `Engineering`, `BCS`, `BIT`) |
| `discipline_group` | `VARCHAR(60)` | `NOT NULL` | Broad academic grouping (e.g., `Engineering`, `Computing & IT`, `Islamic Studies`) |

## 2. `cgpa_bands`
| Column | Data Type | Constraints | Description |
|---|---|---|---|
| `cgpa_band_id` | `TINYINT UNSIGNED` | `PRIMARY KEY AUTO_INCREMENT` | Surrogate primary key for CGPA band |
| `cgpa_range` | `VARCHAR(20)` | `NOT NULL, UNIQUE` | Standardized CGPA interval label (e.g., `3.50 - 4.00`) |
| `min_cgpa` | `DECIMAL(3,2)` | `NOT NULL, CHECK (min_cgpa >= 0.00 AND min_cgpa <= 4.00)` | Lower bound of CGPA band |
| `max_cgpa` | `DECIMAL(3,2)` | `NOT NULL, CHECK (max_cgpa >= min_cgpa AND max_cgpa <= 4.00)` | Upper bound of CGPA band |
| `band_order` | `TINYINT UNSIGNED` | `NOT NULL, UNIQUE` | Sort order from lowest (`1`) to highest (`5`) CGPA band |

## 3. `students`
| Column | Data Type | Constraints | Description | Source CSV Column |
|---|---|---|---|---|
| `student_id` | `INT` | `PRIMARY KEY AUTO_INCREMENT` | Surrogate primary key for respondent | *(Generated)* |
| `survey_timestamp` | `DATETIME` | `NOT NULL` | Standardized submission timestamp | `Timestamp` |
| `gender` | `ENUM('Female','Male')` | `NOT NULL` | Self-reported gender | `Choose your gender` |
| `age` | `TINYINT UNSIGNED` | `NULL, CHECK (age IS NULL OR age BETWEEN 15 AND 60)` | Age in years (`NULL` for 1 missing record) | `Age` |
| `marital_status` | `TINYINT(1)` | `NOT NULL, CHECK (marital_status IN (0, 1))` | `1` = Yes, `0` = No | `Marital status` |
| `course_id` | `INT` | `NOT NULL, FK -> courses(course_id)` | Standardized course identifier | `What is your course?` |
| `study_year` | `TINYINT UNSIGNED` | `NOT NULL, CHECK (study_year BETWEEN 1 AND 4)` | Academic year (`1` to `4`) | `Your current year of Study` |
| `cgpa_band_id` | `TINYINT UNSIGNED` | `NOT NULL, FK -> cgpa_bands(cgpa_band_id)` | Standardized CGPA band identifier | `What is your CGPA?` |

## 4. `mental_health_responses`
| Column | Data Type | Constraints | Description | Source CSV Column |
|---|---|---|---|---|
| `response_id` | `INT` | `PRIMARY KEY AUTO_INCREMENT` | Surrogate primary key | *(Generated)* |
| `student_id` | `INT` | `NOT NULL, UNIQUE, FK -> students(student_id)` | 1-to-1 link to respondent | *(Generated)* |
| `has_depression` | `TINYINT(1)` | `NOT NULL, CHECK (has_depression IN (0, 1))` | `1` = Yes, `0` = No | `Do you have Depression?` |
| `has_anxiety` | `TINYINT(1)` | `NOT NULL, CHECK (has_anxiety IN (0, 1))` | `1` = Yes, `0` = No | `Do you have Anxiety?` |
| `has_panic_attack` | `TINYINT(1)` | `NOT NULL, CHECK (has_panic_attack IN (0, 1))` | `1` = Yes, `0` = No | `Do you have Panic attack?` |
| `sought_specialist_treatment` | `TINYINT(1)` | `NOT NULL, CHECK (sought_specialist_treatment IN (0, 1))` | `1` = Yes, `0` = No | `Did you seek any specialist for a treatment?` |

## 5. `raw_survey_responses` (Staging Table)
| Column | Data Type | Constraints | Description |
|---|---|---|---|
| `raw_id` | `INT` | `PRIMARY KEY AUTO_INCREMENT` | Row number from CSV import |
| `raw_timestamp` | `VARCHAR(30)` | `NULL` | Unparsed timestamp string |
| `raw_gender` | `VARCHAR(20)` | `NULL` | Raw gender string |
| `raw_age` | `VARCHAR(10)` | `NULL` | Raw age string (empty string/NULL preserved) |
| `raw_course` | `VARCHAR(100)` | `NULL` | Raw course string with original casing/spaces |
| `raw_study_year` | `VARCHAR(20)` | `NULL` | Raw year of study string |
| `raw_cgpa` | `VARCHAR(30)` | `NULL` | Raw CGPA range string |
| `raw_marital_status` | `VARCHAR(10)` | `NULL` | Raw marital status (`Yes`/`No`) |
| `raw_depression` | `VARCHAR(10)` | `NULL` | Raw depression response (`Yes`/`No`) |
| `raw_anxiety` | `VARCHAR(10)` | `NULL` | Raw anxiety response (`Yes`/`No`) |
| `raw_panic_attack` | `VARCHAR(10)` | `NULL` | Raw panic attack response (`Yes`/`No`) |
| `raw_specialist_treatment` | `VARCHAR(10)` | `NULL` | Raw specialist treatment response (`Yes`/`No`) |
