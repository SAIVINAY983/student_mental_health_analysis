-- ============================================================================
-- Script: 01_create_database.sql
-- Project: Student Mental Health Analysis Using MySQL
-- Description: Creates the student_mental_health_db database with utf8mb4
--              encoding for reproducible execution on MySQL 8.0+.
-- ============================================================================

DROP DATABASE IF EXISTS student_mental_health_db;

CREATE DATABASE student_mental_health_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE student_mental_health_db;
