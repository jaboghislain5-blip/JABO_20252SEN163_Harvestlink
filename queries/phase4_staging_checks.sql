SELECT COUNT(*) AS total_staged_records
FROM stg_nisr_season_b_raw;

SELECT COUNT(*) AS total_columns
FROM user_tab_columns
WHERE table_name = 'STG_NISR_SEASON_B_RAW';

SELECT *
FROM stg_nisr_season_b_raw
FETCH FIRST 10 ROWS ONLY;

-- Compare record counts
SELECT
    (SELECT COUNT(*) FROM stg_nisr_season_b_raw) AS raw_records,
    (SELECT COUNT(*) FROM stg_nisr_season_b_clean) AS clean_records
FROM dual;

-- See the cleaning audit
SELECT operation_name, rows_affected, details
FROM stg_cleaning_audit
ORDER BY audit_id;

-- Check farmer categories
SELECT farmer_type, COUNT(*) AS total_records
FROM stg_nisr_season_b_clean
GROUP BY farmer_type
ORDER BY farmer_type;

-- Check crop categories
SELECT crop_category, COUNT(*) AS total_records
FROM stg_nisr_season_b_clean
GROUP BY crop_category
ORDER BY crop_category;

-- Check duplicate observation IDs
SELECT source_observation_id, COUNT(*) AS total
FROM stg_nisr_season_b_clean
GROUP BY source_observation_id
HAVING COUNT(*) > 1;

-- Check required values
SELECT
    COUNT(*) AS total_records,

    COUNT(CASE WHEN TRIM(id) IS NULL THEN 1 END)
        AS missing_observation_ids,

    COUNT(CASE WHEN TRIM(segment_id) IS NULL THEN 1 END)
        AS missing_segments,

    COUNT(CASE WHEN TRIM(s1q1) IS NULL THEN 1 END)
        AS missing_provinces,

    COUNT(CASE WHEN TRIM(s1q2) IS NULL THEN 1 END)
        AS missing_districts,

    COUNT(CASE WHEN TRIM(s1q6) IS NULL THEN 1 END)
        AS missing_farmer_ids,

    COUNT(CASE WHEN TRIM(s2q1) IS NULL THEN 1 END)
        AS missing_plot_numbers,

    COUNT(CASE WHEN TRIM(s2q2) IS NULL THEN 1 END)
        AS missing_plot_areas,

    COUNT(CASE WHEN TRIM(s2q4) IS NULL THEN 1 END)
        AS missing_crop_names,

    COUNT(CASE WHEN TRIM(CropCategory) IS NULL THEN 1 END)
        AS missing_crop_categories,

    COUNT(CASE WHEN TRIM(s5q12) IS NULL THEN 1 END)
        AS missing_interview_dates,

    COUNT(CASE WHEN TRIM(plot_weight) IS NULL THEN 1 END)
        AS missing_sampling_weights

FROM stg_nisr_season_b_raw;

--Check observation fields
SELECT
    COUNT(CASE WHEN TRIM(s2q7) IS NULL THEN 1 END)
        AS missing_sowing_dates,

    COUNT(CASE WHEN TRIM(s2q8) IS NULL THEN 1 END)
        AS missing_harvest_periods,

    COUNT(*) AS total_records
FROM stg_nisr_season_b_raw;

