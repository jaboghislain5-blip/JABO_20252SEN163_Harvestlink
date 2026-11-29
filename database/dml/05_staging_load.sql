-- ============================================================
-- Script: 05_staging_load.sql
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda
-- Course: INSY 8311 - Database Development with PL/SQL
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- Purpose: Create a raw staging table for the NISR Season B CSV.
-- Source: sas_2024_seasonB_production.csv
-- Source columns: 98
-- ============================================================

SET DEFINE OFF;

PROMPT Creating the NISR Season B raw staging table...

CREATE TABLE stg_nisr_season_b_raw (

    -- Source identifiers and farmer information
    id VARCHAR2(4000),
    segment_id VARCHAR2(4000),
    s1q1 VARCHAR2(4000),
    s1q2 VARCHAR2(4000),
    s1q3 VARCHAR2(4000),
    s1q4 VARCHAR2(4000),
    s1q6 VARCHAR2(4000),
    s1q7 VARCHAR2(4000),
    s1q8 VARCHAR2(4000),
    s1q9 VARCHAR2(4000),
    s1q14 VARCHAR2(4000),

    -- Plot and crop information
    s2q1 VARCHAR2(4000),
    s1q17 VARCHAR2(4000),
    s1q17_o VARCHAR2(4000),
    s2q2 VARCHAR2(4000),
    s2q3 VARCHAR2(4000),
    s2q4 VARCHAR2(4000),
    s2q4_o VARCHAR2(4000),
    cropcategory VARCHAR2(4000),

    -- Crop production questions
    s2q5 VARCHAR2(4000),
    s2q6 VARCHAR2(4000),
    s2q7 VARCHAR2(4000),
    s2q8 VARCHAR2(4000),
    s2q9 VARCHAR2(4000),
    s2q10 VARCHAR2(4000),
    s2q10_o VARCHAR2(4000),
    s2q11 VARCHAR2(4000),
    s2q12 VARCHAR2(4000),
    s2q13_1 VARCHAR2(4000),
    s2q13_2 VARCHAR2(4000),
    s2q14 VARCHAR2(4000),
    s2q15 VARCHAR2(4000),
    s2q16_1 VARCHAR2(4000),
    s2q16_2 VARCHAR2(4000),
    s2q17 VARCHAR2(4000),
    s2q18 VARCHAR2(4000),
    s2q19_1 VARCHAR2(4000),
    s2q19_2 VARCHAR2(4000),
    s2q19_3 VARCHAR2(4000),
    s2q20_1 VARCHAR2(4000),
    s2q20_2 VARCHAR2(4000),
    s2q21 VARCHAR2(4000),
    s2q22 VARCHAR2(4000),
    s2q23 VARCHAR2(4000),

    -- Repeating explanation fields
    s2q24_a VARCHAR2(4000),
    s2q24_b VARCHAR2(4000),
    s2q24_c VARCHAR2(4000),

    -- Production use and sales
    s2q25 VARCHAR2(4000),
    s2q25_1 VARCHAR2(4000),
    s2q25_2 VARCHAR2(4000),
    s2q25_3 VARCHAR2(4000),
    s2q26 VARCHAR2(4000),
    s2q27 VARCHAR2(4000),
    s2q28 VARCHAR2(4000),
    s2q29 VARCHAR2(4000),
    s2q30 VARCHAR2(4000),
    s2q31 VARCHAR2(4000),
    s2q32 VARCHAR2(4000),
    s2q33 VARCHAR2(4000),
    s2q34 VARCHAR2(4000),
    s2q35 VARCHAR2(4000),
    s2q36 VARCHAR2(4000),
    s2q37 VARCHAR2(4000),
    s2q38 VARCHAR2(4000),
    s2q39 VARCHAR2(4000),
    s2q40 VARCHAR2(4000),
    s2q41 VARCHAR2(4000),
    s2q42 VARCHAR2(4000),
    s2q43 VARCHAR2(4000),
    s2q44 VARCHAR2(4000),
    s2q45 VARCHAR2(4000),
    s2q46 VARCHAR2(4000),
    s2q47 VARCHAR2(4000),
    s2q48 VARCHAR2(4000),
    s2q49 VARCHAR2(4000),
    s2q50 VARCHAR2(4000),

    -- Fertilizer information
    s3q1 VARCHAR2(4000),
    s3q3 VARCHAR2(4000),
    s3q7 VARCHAR2(4000),
    s3q9 VARCHAR2(4000),
    s3q16 VARCHAR2(4000),
    s3q17 VARCHAR2(4000),
    s3q18 VARCHAR2(4000),
    s3q19 VARCHAR2(4000),

    -- Soil erosion and agricultural equipment
    s4q1 VARCHAR2(4000),
    s4q2 VARCHAR2(4000),
    s4q3 VARCHAR2(4000),
    s4q4 VARCHAR2(4000),
    s4q6 VARCHAR2(4000),
    s4q8 VARCHAR2(4000),
    s4q9 VARCHAR2(4000),
    s4q10_1 VARCHAR2(4000),
    s4q11_1 VARCHAR2(4000),
    s4q12_1 VARCHAR2(4000),
    s4q14 VARCHAR2(4000),
    s4q15 VARCHAR2(4000),

    -- Interview date and sampling weight
    s5q12 VARCHAR2(4000),
    plot_weight VARCHAR2(4000)

) TABLESPACE harvest_data;

PROMPT Raw staging table created.


-- ============================================================
-- VERIFY THE STAGING TABLE STRUCTURE
-- ============================================================

SELECT COUNT(*) AS total_columns
FROM user_tab_columns
WHERE table_name = 'STG_NISR_SEASON_B_RAW';

PROMPT Expected source column count: 98.
PROMPT Import the CSV using SQL Developer Import Data.
