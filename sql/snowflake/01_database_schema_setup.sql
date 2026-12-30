-- Database and schemas. Requires a role that can create them.

CREATE DATABASE IF NOT EXISTS THELOOK_DB;

CREATE SCHEMA IF NOT EXISTS THELOOK_DB.RAW;
CREATE SCHEMA IF NOT EXISTS THELOOK_DB.ANALYTICS;

-- dbt builds marts in ANALYTICS_MARTS (target schema + custom "marts" schema).
USE DATABASE THELOOK_DB;
USE SCHEMA RAW;
