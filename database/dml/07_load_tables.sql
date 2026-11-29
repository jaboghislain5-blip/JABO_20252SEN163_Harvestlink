
-- ============================================================
-- Script: 07_load_tables.sql
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda
-- Course: INSY 8311 - Database Development with PL/SQL
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- Purpose: Load normalized NISR Season B survey tables.
-- Source: STG_NISR_SEASON_B_RAW
-- ============================================================

SET DEFINE OFF;
SET SERVEROUTPUT ON;

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

PROMPT Preparing NISR data for normalized loading...


-- ============================================================
-- PART 1: CREATE THE CORRECTED WORKING VIEW
-- IMPORTANT:
-- s2q4   = selected crop option
-- s2q4_o = optional crop-name specification
-- These two fields must remain separate.
-- ============================================================

CREATE OR REPLACE VIEW vw_nisr_season_b_ready AS
SELECT

    -- Source observation and geography
    TO_NUMBER(TRIM(r.id) DEFAULT NULL ON CONVERSION ERROR)
        AS source_observation_id,

    TO_NUMBER(TRIM(r.segment_id) DEFAULT NULL ON CONVERSION ERROR)
        AS segment_id,

    TRIM(r.s1q1) AS province_name,
    TRIM(r.s1q2) AS source_district_label,
    TRIM(r.s1q3) AS stratum,

    TO_NUMBER(TRIM(r.s1q4) DEFAULT NULL ON CONVERSION ERROR)
        AS source_segment_number,

    -- Pseudonymized farmer ID within each segment
    CASE
        WHEN TRIM(r.s1q6) IS NULL THEN NULL
        ELSE
            'F' || LPAD(
                TO_CHAR(
                    DENSE_RANK() OVER (
                        PARTITION BY TRIM(r.segment_id)
                        ORDER BY TRIM(r.s1q6)
                    )
                ),
                5,
                '0'
            )
    END AS farmer_local_id,

    TRIM(r.s1q7) AS farmer_type,

    -- Plot information
    TO_NUMBER(TRIM(r.s2q1) DEFAULT NULL ON CONVERSION ERROR)
        AS plot_no,

    TO_NUMBER(TRIM(r.s2q2) DEFAULT NULL ON CONVERSION ERROR)
        AS plot_area_sqm,

    TRIM(r.s3q3) AS organic_fertilizer_used_on_plot,
    TRIM(r.s3q9) AS inorganic_fertilizer_used_on_plot,
    TRIM(r.s3q17) AS micronutrients_used_on_plot,
    TRIM(r.s3q19) AS pesticide_fungicide_used_on_plot,
    TRIM(r.s4q1) AS erosion_degree,
    TRIM(r.s4q3) AS anti_erosion_activity_on_plot,
    TRIM(r.s4q4) AS anti_erosion_done_current_season,
    TRIM(r.s4q6) AS plot_in_land_consolidation_site,
    TRIM(r.s4q9) AS mechanical_equipment_used_on_plot,
    TRIM(r.s4q10_1) AS ploughing_animals_used_on_plot,
    TRIM(r.s4q11_1) AS tractor_used_on_plot,
    TRIM(r.s4q12_1) AS other_mechanical_equipment_used_on_plot,
    TRIM(r.s4q15) AS plot_irrigated_current_season,

    TO_DATE(
        TRIM(r.s5q12) DEFAULT NULL ON CONVERSION ERROR,
        'DD/MM/YYYY'
    ) AS interview_date,

    TO_NUMBER(
        TRIM(r.plot_weight) DEFAULT NULL ON CONVERSION ERROR
    ) AS plot_sampling_weight,

    -- Crop information
    TRIM(r.CropCategory) AS category_name,

    -- CORRECTED: preserve the selected crop option
    TRIM(r.s2q4) AS source_crop_name,

    -- Keep the optional specification separately
    TRIM(r.s2q4_o) AS source_crop_name_specification,

    -- Respondent information
    TRIM(r.s1q8) AS source_farmer_gender_response,

    TO_NUMBER(
        TRIM(r.s1q9) DEFAULT NULL ON CONVERSION ERROR
    ) AS source_farmer_age_response,

    TRIM(r.s1q14) AS source_farmer_responded_self,
    TRIM(r.s1q17) AS source_respondent_relationship,
    TRIM(r.s1q17_o) AS source_respondent_relationship_other,

    TO_NUMBER(
        TRIM(r.s2q3) DEFAULT NULL ON CONVERSION ERROR
    ) AS source_number_of_main_crops,

    -- General agricultural practice responses
    TRIM(r.s3q1) AS source_organic_fertilizer_any_plot,
    TRIM(r.s3q7) AS source_inorganic_fertilizer_any_plot,
    TRIM(r.s3q16) AS source_micronutrients_any_plot,
    TRIM(r.s3q18) AS source_pesticide_fungicide_any_plot,
    TRIM(r.s4q2) AS source_anti_erosion_any_plot,
    TRIM(r.s4q8) AS source_mechanical_equipment_any_plot,
    TRIM(r.s4q14) AS source_irrigation_any_plot,

    -- Crop production responses
    TO_NUMBER(TRIM(r.s2q5) DEFAULT NULL ON CONVERSION ERROR) AS s2q5,
    TO_NUMBER(TRIM(r.s2q6) DEFAULT NULL ON CONVERSION ERROR) AS s2q6,

    -- These remain text because they are source survey responses
    TRIM(r.s2q7) AS s2q7,
    TRIM(r.s2q8) AS s2q8,

    TRIM(r.s2q9) AS s2q9,
    TRIM(r.s2q10) AS s2q10,
    TRIM(r.s2q10_o) AS s2q10_o,
    TRIM(r.s2q11) AS s2q11,
    TRIM(r.s2q12) AS s2q12,

    TRIM(r.s2q13_1) AS s2q13_1,
    TO_NUMBER(TRIM(r.s2q13_2) DEFAULT NULL ON CONVERSION ERROR) AS s2q13_2,
    TO_NUMBER(TRIM(r.s2q14) DEFAULT NULL ON CONVERSION ERROR) AS s2q14,
    TO_NUMBER(TRIM(r.s2q15) DEFAULT NULL ON CONVERSION ERROR) AS s2q15,

    TRIM(r.s2q16_1) AS s2q16_1,
    TO_NUMBER(TRIM(r.s2q16_2) DEFAULT NULL ON CONVERSION ERROR) AS s2q16_2,
    TO_NUMBER(TRIM(r.s2q17) DEFAULT NULL ON CONVERSION ERROR) AS s2q17,
    TO_NUMBER(TRIM(r.s2q18) DEFAULT NULL ON CONVERSION ERROR) AS s2q18,

    TRIM(r.s2q19_1) AS s2q19_1,
    TO_NUMBER(TRIM(r.s2q19_2) DEFAULT NULL ON CONVERSION ERROR) AS s2q19_2,
    TO_NUMBER(TRIM(r.s2q19_3) DEFAULT NULL ON CONVERSION ERROR) AS s2q19_3,

    TO_NUMBER(TRIM(r.s2q20_1) DEFAULT NULL ON CONVERSION ERROR) AS s2q20_1,
    TO_NUMBER(TRIM(r.s2q20_2) DEFAULT NULL ON CONVERSION ERROR) AS s2q20_2,
    TO_NUMBER(TRIM(r.s2q21) DEFAULT NULL ON CONVERSION ERROR) AS s2q21,
    TO_NUMBER(TRIM(r.s2q22) DEFAULT NULL ON CONVERSION ERROR) AS s2q22,
    TRIM(r.s2q23) AS s2q23,

    TO_NUMBER(TRIM(r.s2q25) DEFAULT NULL ON CONVERSION ERROR) AS s2q25,
    TO_NUMBER(TRIM(r.s2q25_1) DEFAULT NULL ON CONVERSION ERROR) AS s2q25_1,
    TO_NUMBER(TRIM(r.s2q25_2) DEFAULT NULL ON CONVERSION ERROR) AS s2q25_2,
    TO_NUMBER(TRIM(r.s2q25_3) DEFAULT NULL ON CONVERSION ERROR) AS s2q25_3,
    TO_NUMBER(TRIM(r.s2q26) DEFAULT NULL ON CONVERSION ERROR) AS s2q26,
    TRIM(r.s2q27) AS s2q27,
    TO_NUMBER(TRIM(r.s2q28) DEFAULT NULL ON CONVERSION ERROR) AS s2q28,
    TO_NUMBER(TRIM(r.s2q29) DEFAULT NULL ON CONVERSION ERROR) AS s2q29,
    TO_NUMBER(TRIM(r.s2q30) DEFAULT NULL ON CONVERSION ERROR) AS s2q30,
    TO_NUMBER(TRIM(r.s2q31) DEFAULT NULL ON CONVERSION ERROR) AS s2q31,
    TO_NUMBER(TRIM(r.s2q32) DEFAULT NULL ON CONVERSION ERROR) AS s2q32,
    TO_NUMBER(TRIM(r.s2q33) DEFAULT NULL ON CONVERSION ERROR) AS s2q33,
    TO_NUMBER(TRIM(r.s2q34) DEFAULT NULL ON CONVERSION ERROR) AS s2q34,
    TO_NUMBER(TRIM(r.s2q35) DEFAULT NULL ON CONVERSION ERROR) AS s2q35,
    TO_NUMBER(TRIM(r.s2q36) DEFAULT NULL ON CONVERSION ERROR) AS s2q36,
    TRIM(r.s2q37) AS s2q37,
    TO_NUMBER(TRIM(r.s2q38) DEFAULT NULL ON CONVERSION ERROR) AS s2q38,
    TO_NUMBER(TRIM(r.s2q39) DEFAULT NULL ON CONVERSION ERROR) AS s2q39,
    TO_NUMBER(TRIM(r.s2q40) DEFAULT NULL ON CONVERSION ERROR) AS s2q40,
    TO_NUMBER(TRIM(r.s2q41) DEFAULT NULL ON CONVERSION ERROR) AS s2q41,
    TO_NUMBER(TRIM(r.s2q42) DEFAULT NULL ON CONVERSION ERROR) AS s2q42,
    TO_NUMBER(TRIM(r.s2q43) DEFAULT NULL ON CONVERSION ERROR) AS s2q43,
    TO_NUMBER(TRIM(r.s2q44) DEFAULT NULL ON CONVERSION ERROR) AS s2q44,
    TO_NUMBER(TRIM(r.s2q45) DEFAULT NULL ON CONVERSION ERROR) AS s2q45,
    TO_NUMBER(TRIM(r.s2q46) DEFAULT NULL ON CONVERSION ERROR) AS s2q46,
    TO_NUMBER(TRIM(r.s2q47) DEFAULT NULL ON CONVERSION ERROR) AS s2q47,
    TO_NUMBER(TRIM(r.s2q48) DEFAULT NULL ON CONVERSION ERROR) AS s2q48,
    TO_NUMBER(TRIM(r.s2q49) DEFAULT NULL ON CONVERSION ERROR) AS s2q49,
    TO_NUMBER(TRIM(r.s2q50) DEFAULT NULL ON CONVERSION ERROR) AS s2q50,

    -- Explanation fields
    TRIM(r.s2q24_a) AS explanation_1,
    TRIM(r.s2q24_b) AS explanation_2,
    TRIM(r.s2q24_c) AS explanation_3

FROM stg_nisr_season_b_raw r;


PROMPT Corrected working view created.


-- ============================================================
-- PART 2: PRE-LOAD VALIDATION
-- No target records are inserted until all checks pass.
-- ============================================================

DECLARE
    v_bad NUMBER;
    v_existing NUMBER;
BEGIN

    -- Check that the nine target tables are empty.
    SELECT
        (SELECT COUNT(*) FROM province) +
        (SELECT COUNT(*) FROM district) +
        (SELECT COUNT(*) FROM survey_segment) +
        (SELECT COUNT(*) FROM survey_farmer) +
        (SELECT COUNT(*) FROM plot) +
        (SELECT COUNT(*) FROM crop_category) +
        (SELECT COUNT(*) FROM crop) +
        (SELECT COUNT(*) FROM plot_crop_observation) +
        (SELECT COUNT(*) FROM plot_crop_explanation)
    INTO v_existing
    FROM dual;

    IF v_existing > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20007,
            'Target tables are not empty. Loading stopped to prevent duplicates.'
        );
    END IF;


    -- Required source values and conversions
    SELECT COUNT(*)
    INTO v_bad
    FROM vw_nisr_season_b_ready
    WHERE source_observation_id IS NULL
       OR segment_id IS NULL
       OR province_name IS NULL
       OR source_district_label IS NULL
       OR stratum IS NULL
       OR source_segment_number IS NULL
       OR farmer_local_id IS NULL
       OR farmer_type IS NULL
       OR plot_no IS NULL
       OR plot_area_sqm IS NULL
       OR interview_date IS NULL
       OR plot_sampling_weight IS NULL
       OR category_name IS NULL
       OR source_crop_name IS NULL;

    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Pre-load stopped: ' || v_bad ||
            ' rows have missing or invalid mandatory values.'
        );
    END IF;


    -- Plot area must not be negative
    SELECT COUNT(*)
    INTO v_bad
    FROM vw_nisr_season_b_ready
    WHERE plot_area_sqm < 0;

    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20008,
            'Pre-load stopped: negative plot areas were found.'
        );
    END IF;


    -- Duplicate source observation IDs
    SELECT COUNT(*)
    INTO v_bad
    FROM (
        SELECT source_observation_id
        FROM vw_nisr_season_b_ready
        GROUP BY source_observation_id
        HAVING COUNT(*) > 1
    );

    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'Pre-load stopped: duplicate source observation IDs were found.'
        );
    END IF;


    -- Segment information must be consistent
    SELECT COUNT(*)
    INTO v_bad
    FROM (
        SELECT segment_id
        FROM vw_nisr_season_b_ready
        GROUP BY segment_id
        HAVING COUNT(DISTINCT province_name) > 1
            OR COUNT(DISTINCT source_district_label) > 1
            OR COUNT(DISTINCT stratum) > 1
            OR COUNT(DISTINCT source_segment_number) > 1
    );

    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'Pre-load stopped: inconsistent survey-segment information was found.'
        );
    END IF;


    -- Farmer type must be consistent per farmer and segment
    SELECT COUNT(*)
    INTO v_bad
    FROM (
        SELECT segment_id, farmer_local_id
        FROM vw_nisr_season_b_ready
        GROUP BY segment_id, farmer_local_id
        HAVING COUNT(DISTINCT farmer_type) > 1
    );

    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'Pre-load stopped: inconsistent farmer types were found.'
        );
    END IF;


    -- Crop option must map to one category
    -- s2q4 is the selected option, not s2q4_o.
    SELECT COUNT(*)
    INTO v_bad
    FROM (
        SELECT source_crop_name
        FROM vw_nisr_season_b_ready
        GROUP BY source_crop_name
        HAVING COUNT(DISTINCT category_name) > 1
    );

    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'Pre-load stopped: a crop option maps to multiple categories.'
        );
    END IF;


    -- Plot-level information must be consistent for each plot key.
    -- A mix of NULL and non-NULL values is also treated as a conflict.
    SELECT COUNT(*)
    INTO v_bad
    FROM (
        SELECT
            segment_id,
            farmer_local_id,
            plot_no
        FROM vw_nisr_season_b_ready
        GROUP BY
            segment_id,
            farmer_local_id,
            plot_no
        HAVING
            COUNT(DISTINCT plot_area_sqm) > 1

            OR COUNT(DISTINCT organic_fertilizer_used_on_plot)
               + CASE WHEN COUNT(organic_fertilizer_used_on_plot) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT inorganic_fertilizer_used_on_plot)
               + CASE WHEN COUNT(inorganic_fertilizer_used_on_plot) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT micronutrients_used_on_plot)
               + CASE WHEN COUNT(micronutrients_used_on_plot) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT pesticide_fungicide_used_on_plot)
               + CASE WHEN COUNT(pesticide_fungicide_used_on_plot) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT erosion_degree)
               + CASE WHEN COUNT(erosion_degree) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT anti_erosion_activity_on_plot)
               + CASE WHEN COUNT(anti_erosion_activity_on_plot) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT anti_erosion_done_current_season)
               + CASE WHEN COUNT(anti_erosion_done_current_season) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT plot_in_land_consolidation_site)
               + CASE WHEN COUNT(plot_in_land_consolidation_site) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT mechanical_equipment_used_on_plot)
               + CASE WHEN COUNT(mechanical_equipment_used_on_plot) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT ploughing_animals_used_on_plot)
               + CASE WHEN COUNT(ploughing_animals_used_on_plot) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT tractor_used_on_plot)
               + CASE WHEN COUNT(tractor_used_on_plot) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT other_mechanical_equipment_used_on_plot)
               + CASE WHEN COUNT(other_mechanical_equipment_used_on_plot) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT plot_irrigated_current_season)
               + CASE WHEN COUNT(plot_irrigated_current_season) < COUNT(*) THEN 1 ELSE 0 END > 1

            OR COUNT(DISTINCT interview_date) > 1
            OR COUNT(DISTINCT plot_sampling_weight) > 1
    );

    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'Pre-load stopped: inconsistent plot-level information was found.'
        );
    END IF;


    DBMS_OUTPUT.PUT_LINE(
        'All pre-load validation checks passed.'
    );

END;
/


-- ============================================================
-- PART 3: LOAD PROVINCE
-- ============================================================

PROMPT Loading PROVINCE...

INSERT INTO province (
    province_name
)
SELECT DISTINCT
    province_name
FROM vw_nisr_season_b_ready;


-- ============================================================
-- PART 4: LOAD DISTRICT
-- ============================================================

PROMPT Loading DISTRICT...

INSERT INTO district (
    province_id,
    source_district_label
)
SELECT DISTINCT
    p.province_id,
    r.source_district_label
FROM vw_nisr_season_b_ready r
JOIN province p
    ON p.province_name = r.province_name;


-- ============================================================
-- PART 5: LOAD SURVEY_SEGMENT
-- ============================================================

PROMPT Loading SURVEY_SEGMENT...

INSERT INTO survey_segment (
    segment_id,
    district_id,
    stratum,
    source_segment_number
)
SELECT DISTINCT
    r.segment_id,
    d.district_id,
    r.stratum,
    r.source_segment_number
FROM vw_nisr_season_b_ready r
JOIN province p
    ON p.province_name = r.province_name
JOIN district d
    ON d.province_id = p.province_id
   AND d.source_district_label = r.source_district_label;


-- ============================================================
-- PART 6: LOAD SURVEY_FARMER
-- ============================================================

PROMPT Loading SURVEY_FARMER...

INSERT INTO survey_farmer (
    segment_id,
    farmer_local_id,
    farmer_type
)
SELECT DISTINCT
    segment_id,
    farmer_local_id,
    farmer_type
FROM vw_nisr_season_b_ready;


-- ============================================================
-- PART 7: LOAD PLOT
-- ============================================================

PROMPT Loading PLOT...

INSERT INTO plot (
    segment_id,
    farmer_local_id,
    plot_no,
    plot_area_sqm,
    organic_fertilizer_used_on_plot,
    inorganic_fertilizer_used_on_plot,
    micronutrients_used_on_plot,
    pesticide_fungicide_used_on_plot,
    erosion_degree,
    anti_erosion_activity_on_plot,
    anti_erosion_done_current_season,
    plot_in_land_consolidation_site,
    mechanical_equipment_used_on_plot,
    ploughing_animals_used_on_plot,
    tractor_used_on_plot,
    other_mechanical_equipment_used_on_plot,
    plot_irrigated_current_season,
    interview_date,
    plot_sampling_weight
)
SELECT DISTINCT
    segment_id,
    farmer_local_id,
    plot_no,
    plot_area_sqm,
    organic_fertilizer_used_on_plot,
    inorganic_fertilizer_used_on_plot,
    micronutrients_used_on_plot,
    pesticide_fungicide_used_on_plot,
    erosion_degree,
    anti_erosion_activity_on_plot,
    anti_erosion_done_current_season,
    plot_in_land_consolidation_site,
    mechanical_equipment_used_on_plot,
    ploughing_animals_used_on_plot,
    tractor_used_on_plot,
    other_mechanical_equipment_used_on_plot,
    plot_irrigated_current_season,
    interview_date,
    plot_sampling_weight
FROM vw_nisr_season_b_ready;


-- ============================================================
-- PART 8: LOAD CROP_CATEGORY
-- ============================================================

PROMPT Loading CROP_CATEGORY...

INSERT INTO crop_category (
    category_name
)
SELECT DISTINCT
    category_name
FROM vw_nisr_season_b_ready;


-- ============================================================
-- PART 9: LOAD CROP
-- ============================================================

PROMPT Loading CROP...

INSERT INTO crop (
    source_crop_name,
    category_id
)
SELECT DISTINCT
    r.source_crop_name,
    cc.category_id
FROM vw_nisr_season_b_ready r
JOIN crop_category cc
    ON cc.category_name = r.category_name;


-- ============================================================
-- PART 10: LOAD PLOT_CROP_OBSERVATION
-- ============================================================

PROMPT Loading PLOT_CROP_OBSERVATION...

INSERT INTO plot_crop_observation (
    source_observation_id,
    segment_id,
    farmer_local_id,
    plot_no,
    crop_id,
    source_crop_name_specification,
    source_farmer_gender_response,
    source_farmer_age_response,
    source_farmer_responded_self,
    source_respondent_relationship,
    source_respondent_relationship_other,
    source_number_of_main_crops,
    source_organic_fertilizer_any_plot,
    source_inorganic_fertilizer_any_plot,
    source_micronutrients_any_plot,
    source_pesticide_fungicide_any_plot,
    source_anti_erosion_any_plot,
    source_mechanical_equipment_any_plot,
    source_irrigation_any_plot,
    s2q5,
    s2q6,
    s2q7,
    s2q8,
    s2q9,
    s2q10,
    s2q10_o,
    s2q11,
    s2q12,
    s2q13_1,
    s2q13_2,
    s2q14,
    s2q15,
    s2q16_1,
    s2q16_2,
    s2q17,
    s2q18,
    s2q19_1,
    s2q19_2,
    s2q19_3,
    s2q20_1,
    s2q20_2,
    s2q21,
    s2q22,
    s2q23,
    s2q25,
    s2q25_1,
    s2q25_2,
    s2q25_3,
    s2q26,
    s2q27,
    s2q28,
    s2q29,
    s2q30,
    s2q31,
    s2q32,
    s2q33,
    s2q34,
    s2q35,
    s2q36,
    s2q37,
    s2q38,
    s2q39,
    s2q40,
    s2q41,
    s2q42,
    s2q43,
    s2q44,
    s2q45,
    s2q46,
    s2q47,
    s2q48,
    s2q49,
    s2q50
)
SELECT
    r.source_observation_id,
    r.segment_id,
    r.farmer_local_id,
    r.plot_no,
    c.crop_id,
    r.source_crop_name_specification,
    r.source_farmer_gender_response,
    r.source_farmer_age_response,
    r.source_farmer_responded_self,
    r.source_respondent_relationship,
    r.source_respondent_relationship_other,
    r.source_number_of_main_crops,
    r.source_organic_fertilizer_any_plot,
    r.source_inorganic_fertilizer_any_plot,
    r.source_micronutrients_any_plot,
    r.source_pesticide_fungicide_any_plot,
    r.source_anti_erosion_any_plot,
    r.source_mechanical_equipment_any_plot,
    r.source_irrigation_any_plot,
    r.s2q5,
    r.s2q6,
    r.s2q7,
    r.s2q8,
    r.s2q9,
    r.s2q10,
    r.s2q10_o,
    r.s2q11,
    r.s2q12,
    r.s2q13_1,
    r.s2q13_2,
    r.s2q14,
    r.s2q15,
    r.s2q16_1,
    r.s2q16_2,
    r.s2q17,
    r.s2q18,
    r.s2q19_1,
    r.s2q19_2,
    r.s2q19_3,
    r.s2q20_1,
    r.s2q20_2,
    r.s2q21,
    r.s2q22,
    r.s2q23,
    r.s2q25,
    r.s2q25_1,
    r.s2q25_2,
    r.s2q25_3,
    r.s2q26,
    r.s2q27,
    r.s2q28,
    r.s2q29,
    r.s2q30,
    r.s2q31,
    r.s2q32,
    r.s2q33,
    r.s2q34,
    r.s2q35,
    r.s2q36,
    r.s2q37,
    r.s2q38,
    r.s2q39,
    r.s2q40,
    r.s2q41,
    r.s2q42,
    r.s2q43,
    r.s2q44,
    r.s2q45,
    r.s2q46,
    r.s2q47,
    r.s2q48,
    r.s2q49,
    r.s2q50
FROM vw_nisr_season_b_ready r
JOIN crop c
    ON c.source_crop_name = r.source_crop_name;


-- ============================================================
-- PART 11: LOAD PLOT_CROP_EXPLANATION
-- Each source explanation slot becomes a separate child row.
-- Blank explanations are preserved as absent child rows.
-- ============================================================

PROMPT Loading PLOT_CROP_EXPLANATION...

INSERT INTO plot_crop_explanation (
    source_observation_id,
    sequence_no,
    explanation_text
)
SELECT
    source_observation_id,
    1,
    explanation_1
FROM vw_nisr_season_b_ready
WHERE explanation_1 IS NOT NULL

UNION ALL

SELECT
    source_observation_id,
    2,
    explanation_2
FROM vw_nisr_season_b_ready
WHERE explanation_2 IS NOT NULL

UNION ALL

SELECT
    source_observation_id,
    3,
    explanation_3
FROM vw_nisr_season_b_ready
WHERE explanation_3 IS NOT NULL;


-- ============================================================
-- PART 12: COMMIT THE LOAD
-- ============================================================

COMMIT;

PROMPT NISR survey data loading completed successfully.


-- ============================================================
-- PART 13: VERIFY THE NINE LOADED TABLES
-- ============================================================

SELECT 'PROVINCE' AS table_name, COUNT(*) AS total_records
FROM province

UNION ALL
SELECT 'DISTRICT', COUNT(*) FROM district

UNION ALL
SELECT 'SURVEY_SEGMENT', COUNT(*) FROM survey_segment

UNION ALL
SELECT 'SURVEY_FARMER', COUNT(*) FROM survey_farmer

UNION ALL
SELECT 'PLOT', COUNT(*) FROM plot

UNION ALL
SELECT 'CROP_CATEGORY', COUNT(*) FROM crop_category

UNION ALL
SELECT 'CROP', COUNT(*) FROM crop

UNION ALL
SELECT 'PLOT_CROP_OBSERVATION', COUNT(*) FROM plot_crop_observation

UNION ALL
SELECT 'PLOT_CROP_EXPLANATION', COUNT(*) FROM plot_crop_explanation

ORDER BY table_name;


-- Compare raw source rows and loaded production observations
SELECT
    (SELECT COUNT(*) FROM stg_nisr_season_b_raw)
        AS raw_records,

    (SELECT COUNT(*) FROM plot_crop_observation)
        AS loaded_observations

FROM dual;


-- ============================================================
-- END OF SCRIPT
-- ============================================================


SELECT 'PROVINCE' AS table_name, COUNT(*) AS total_records
FROM province
UNION ALL
SELECT 'DISTRICT', COUNT(*) FROM district
UNION ALL
SELECT 'SURVEY_SEGMENT', COUNT(*) FROM survey_segment
UNION ALL
SELECT 'SURVEY_FARMER', COUNT(*) FROM survey_farmer
UNION ALL
SELECT 'PLOT', COUNT(*) FROM plot
UNION ALL
SELECT 'CROP_CATEGORY', COUNT(*) FROM crop_category
UNION ALL
SELECT 'CROP', COUNT(*) FROM crop
UNION ALL
SELECT 'PLOT_CROP_OBSERVATION', COUNT(*) FROM plot_crop_observation
UNION ALL
SELECT 'PLOT_CROP_EXPLANATION', COUNT(*) FROM plot_crop_explanation
ORDER BY table_name;

SELECT
    (SELECT COUNT(*) FROM stg_nisr_season_b_raw) AS raw_records,
    (SELECT COUNT(*) FROM plot_crop_observation) AS loaded_records
FROM dual;