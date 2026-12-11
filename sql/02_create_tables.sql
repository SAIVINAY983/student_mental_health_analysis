-- ============================================================================
-- Script: 02_create_tables.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Creates staging and 3NF normalized tables with primary keys,
--              foreign keys, UNIQUE constraints, NOT NULL constraints, and
--              CHECK constraints for MySQL 8.0+.
-- ============================================================================

USE student_mental_health_db;

-- Drop tables in reverse dependency order for clean re-execution
DROP TABLE IF EXISTS mental_health_responses;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS cgpa_bands;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS raw_survey_responses;

-- ----------------------------------------------------------------------------
-- 1. Staging Table: raw_survey_responses
--    Preserves raw CSV columns prior to SQL-based cleaning & standardization.
-- ----------------------------------------------------------------------------
CREATE TABLE raw_survey_responses (
    raw_id                   INT          NOT NULL AUTO_INCREMENT,
    raw_timestamp            VARCHAR(30)  NULL,
    raw_gender               VARCHAR(20)  NULL,
    raw_age                  VARCHAR(10)  NULL,
    raw_course               VARCHAR(100) NULL,
    raw_study_year           VARCHAR(20)  NULL,
    raw_cgpa                 VARCHAR(30)  NULL,
    raw_marital_status       VARCHAR(10)  NULL,
    raw_depression           VARCHAR(10)  NULL,
    raw_anxiety              VARCHAR(10)  NULL,
    raw_panic_attack         VARCHAR(10)  NULL,
    raw_specialist_treatment VARCHAR(10)  NULL,
    PRIMARY KEY (raw_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. Dimension Table: courses
--    Standardized academic courses mapped to broad discipline groups.
-- ----------------------------------------------------------------------------
CREATE TABLE courses (
    course_id        INT          NOT NULL AUTO_INCREMENT,
    course_name      VARCHAR(100) NOT NULL,
    discipline_group VARCHAR(60)  NOT NULL,
    PRIMARY KEY (course_id),
    CONSTRAINT uq_courses_name UNIQUE (course_name)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. Dimension Table: cgpa_bands
--    Ordered CGPA interval lookup table for numeric sorting and range queries.
-- ----------------------------------------------------------------------------
CREATE TABLE cgpa_bands (
    cgpa_band_id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    cgpa_range   VARCHAR(20)      NOT NULL,
    min_cgpa     DECIMAL(3,2)     NOT NULL,
    max_cgpa     DECIMAL(3,2)     NOT NULL,
    band_order   TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (cgpa_band_id),
    CONSTRAINT uq_cgpa_range UNIQUE (cgpa_range),
    CONSTRAINT uq_cgpa_band_order UNIQUE (band_order),
    CONSTRAINT chk_cgpa_min CHECK (min_cgpa >= 0.00 AND min_cgpa <= 4.00),
    CONSTRAINT chk_cgpa_max CHECK (max_cgpa >= min_cgpa AND max_cgpa <= 4.00)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. Core Entity Table: students
--    Cleaned demographic and academic profile for each survey respondent.
-- ----------------------------------------------------------------------------
CREATE TABLE students (
    student_id       INT                     NOT NULL AUTO_INCREMENT,
    survey_timestamp DATETIME                NOT NULL,
    gender           ENUM('Female', 'Male')  NOT NULL,
    age              TINYINT UNSIGNED        NULL,
    marital_status   TINYINT(1)              NOT NULL,
    course_id        INT                     NOT NULL,
    study_year       TINYINT UNSIGNED        NOT NULL,
    cgpa_band_id     TINYINT UNSIGNED        NOT NULL,
    PRIMARY KEY (student_id),
    CONSTRAINT chk_students_age CHECK (age IS NULL OR age BETWEEN 15 AND 60),
    CONSTRAINT chk_students_marital CHECK (marital_status IN (0, 1)),
    CONSTRAINT chk_students_study_year CHECK (study_year BETWEEN 1 AND 4),
    CONSTRAINT fk_students_course
        FOREIGN KEY (course_id) REFERENCES courses (course_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_students_cgpa_band
        FOREIGN KEY (cgpa_band_id) REFERENCES cgpa_bands (cgpa_band_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. Dependent Fact Table: mental_health_responses
--    Self-reported mental health indicators & specialist treatment status (1:1).
-- ----------------------------------------------------------------------------
CREATE TABLE mental_health_responses (
    response_id                 INT        NOT NULL AUTO_INCREMENT,
    student_id                  INT        NOT NULL,
    has_depression              TINYINT(1) NOT NULL,
    has_anxiety                 TINYINT(1) NOT NULL,
    has_panic_attack            TINYINT(1) NOT NULL,
    sought_specialist_treatment TINYINT(1) NOT NULL,
    PRIMARY KEY (response_id),
    CONSTRAINT uq_mhr_student UNIQUE (student_id),
    CONSTRAINT chk_mhr_depression CHECK (has_depression IN (0, 1)),
    CONSTRAINT chk_mhr_anxiety CHECK (has_anxiety IN (0, 1)),
    CONSTRAINT chk_mhr_panic CHECK (has_panic_attack IN (0, 1)),
    CONSTRAINT chk_mhr_treatment CHECK (sought_specialist_treatment IN (0, 1)),
    CONSTRAINT fk_mhr_student
        FOREIGN KEY (student_id) REFERENCES students (student_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;
