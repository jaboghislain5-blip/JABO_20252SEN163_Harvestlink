
-- ============================================================
-- Script: 10_validation.sql
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda
-- Course: INSY 8311 - Database Development with PL/SQL
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- Purpose: Validate loaded data and database integrity.
-- ============================================================

SET SERVEROUTPUT ON SIZE UNLIMITED;
SET PAGESIZE 1000;
SET LINESIZE 200;

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

PROMPT ================================================
PROMPT HARVESTLINK RWANDA - FINAL DATA VALIDATION
PROMPT ================================================


-- ============================================================
-- PART 1: VERIFY CURRENT DATABASE CONNECTION
-- ============================================================

PROMPT Checking current PDB...

SELECT
    SYS_CONTEXT('USERENV', 'CON_NAME') AS current_pdb,
    USER AS current_user
FROM dual;


-- ============================================================
-- PART 2: VERIFY SOURCE AND TARGET RECORD COUNTS
-- ============================================================

PROMPT Comparing raw source rows with loaded observations...

SELECT
    (SELECT COUNT(*)
     FROM stg_nisr_season_b_raw) AS raw_source_records,

    (SELECT COUNT(*)
     FROM stg_nisr_season_b_clean) AS clean_working_records,

    (SELECT COUNT(*)
     FROM plot_crop_observation) AS loaded_observations,

    CASE
        WHEN (SELECT COUNT(*) FROM stg_nisr_season_b_raw)
           = (SELECT COUNT(*) FROM plot_crop_observation)
        THEN 'PASS'
        ELSE 'REVIEW REQUIRED'
    END AS observation_count_status

FROM dual;


-- ============================================================
-- PART 3: VERIFY ALL 22 TABLE RECORD COUNTS
-- ============================================================

PROMPT Checking all project tables...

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

UNION ALL
SELECT 'COOPERATIVE', COUNT(*) FROM cooperative

UNION ALL
SELECT 'COOPERATIVE_MEMBER', COUNT(*) FROM cooperative_member

UNION ALL
SELECT 'SYSTEM_USER', COUNT(*) FROM system_user

UNION ALL
SELECT 'COOP_CROP', COUNT(*) FROM coop_crop

UNION ALL
SELECT 'STORAGE_LOCATION', COUNT(*) FROM storage_location

UNION ALL
SELECT 'PRODUCE_RECEIPT', COUNT(*) FROM produce_receipt

UNION ALL
SELECT 'RECEIPT_DETAIL', COUNT(*) FROM receipt_detail

UNION ALL
SELECT 'STOCK_MOVEMENT', COUNT(*) FROM stock_movement

UNION ALL
SELECT 'PHYSICAL_STOCK_COUNT', COUNT(*) FROM physical_stock_count

UNION ALL
SELECT 'COUNT_DETAIL', COUNT(*) FROM count_detail

UNION ALL
SELECT 'STOCK_RECONCILIATION', COUNT(*) FROM stock_reconciliation

UNION ALL
SELECT 'LOSS_RECORD', COUNT(*) FROM loss_record

UNION ALL
SELECT 'AUDIT_LOG', COUNT(*) FROM audit_log

ORDER BY table_name;


-- ============================================================
-- PART 4: CHECK REFERENTIAL INTEGRITY
-- Each result should have ZERO orphan records.
-- ============================================================

PROMPT Checking foreign-key relationships...

SELECT
    'DISTRICT -> PROVINCE' AS relationship,
    COUNT(*) AS orphan_records
FROM district d
WHERE NOT EXISTS (
    SELECT 1
    FROM province p
    WHERE p.province_id = d.province_id
)

UNION ALL

SELECT
    'SURVEY_SEGMENT -> DISTRICT',
    COUNT(*)
FROM survey_segment s
WHERE NOT EXISTS (
    SELECT 1
    FROM district d
    WHERE d.district_id = s.district_id
)

UNION ALL

SELECT
    'SURVEY_FARMER -> SURVEY_SEGMENT',
    COUNT(*)
FROM survey_farmer f
WHERE NOT EXISTS (
    SELECT 1
    FROM survey_segment s
    WHERE s.segment_id = f.segment_id
)

UNION ALL

SELECT
    'PLOT -> SURVEY_FARMER',
    COUNT(*)
FROM plot p
WHERE NOT EXISTS (
    SELECT 1
    FROM survey_farmer f
    WHERE f.segment_id = p.segment_id
      AND f.farmer_local_id = p.farmer_local_id
)

UNION ALL

SELECT
    'CROP -> CROP_CATEGORY',
    COUNT(*)
FROM crop c
WHERE NOT EXISTS (
    SELECT 1
    FROM crop_category cc
    WHERE cc.category_id = c.category_id
)

UNION ALL

SELECT
    'OBSERVATION -> PLOT',
    COUNT(*)
FROM plot_crop_observation o
WHERE NOT EXISTS (
    SELECT 1
    FROM plot p
    WHERE p.segment_id = o.segment_id
      AND p.farmer_local_id = o.farmer_local_id
      AND p.plot_no = o.plot_no
)

UNION ALL

SELECT
    'OBSERVATION -> CROP',
    COUNT(*)
FROM plot_crop_observation o
WHERE NOT EXISTS (
    SELECT 1
    FROM crop c
    WHERE c.crop_id = o.crop_id
)

UNION ALL

SELECT
    'EXPLANATION -> OBSERVATION',
    COUNT(*)
FROM plot_crop_explanation e
WHERE NOT EXISTS (
    SELECT 1
    FROM plot_crop_observation o
    WHERE o.source_observation_id = e.source_observation_id
)

UNION ALL

SELECT
    'MEMBER -> COOPERATIVE',
    COUNT(*)
FROM cooperative_member m
WHERE NOT EXISTS (
    SELECT 1
    FROM cooperative c
    WHERE c.cooperative_id = m.cooperative_id
)

UNION ALL

SELECT
    'SYSTEM_USER -> COOPERATIVE',
    COUNT(*)
FROM system_user u
WHERE NOT EXISTS (
    SELECT 1
    FROM cooperative c
    WHERE c.cooperative_id = u.cooperative_id
)

UNION ALL

SELECT
    'COOP_CROP -> COOPERATIVE',
    COUNT(*)
FROM coop_crop cc
WHERE NOT EXISTS (
    SELECT 1
    FROM cooperative c
    WHERE c.cooperative_id = cc.cooperative_id
)

UNION ALL

SELECT
    'STORAGE_LOCATION -> COOPERATIVE',
    COUNT(*)
FROM storage_location sl
WHERE NOT EXISTS (
    SELECT 1
    FROM cooperative c
    WHERE c.cooperative_id = sl.cooperative_id
)

UNION ALL

SELECT
    'RECEIPT -> COOPERATIVE',
    COUNT(*)
FROM produce_receipt r
WHERE NOT EXISTS (
    SELECT 1
    FROM cooperative c
    WHERE c.cooperative_id = r.cooperative_id
)

UNION ALL

SELECT
    'RECEIPT -> MEMBER',
    COUNT(*)
FROM produce_receipt r
WHERE NOT EXISTS (
    SELECT 1
    FROM cooperative_member m
    WHERE m.member_id = r.member_id
)

UNION ALL

SELECT
    'RECEIPT -> SYSTEM_USER',
    COUNT(*)
FROM produce_receipt r
WHERE NOT EXISTS (
    SELECT 1
    FROM system_user u
    WHERE u.user_id = r.received_by_user_id
)

UNION ALL

SELECT
    'RECEIPT_DETAIL -> RECEIPT',
    COUNT(*)
FROM receipt_detail rd
WHERE NOT EXISTS (
    SELECT 1
    FROM produce_receipt r
    WHERE r.receipt_id = rd.receipt_id
)

UNION ALL

SELECT
    'RECEIPT_DETAIL -> COOP_CROP',
    COUNT(*)
FROM receipt_detail rd
WHERE NOT EXISTS (
    SELECT 1
    FROM coop_crop cc
    WHERE cc.coop_crop_id = rd.coop_crop_id
)

UNION ALL

SELECT
    'STOCK_MOVEMENT -> COOP_CROP',
    COUNT(*)
FROM stock_movement sm
WHERE NOT EXISTS (
    SELECT 1
    FROM coop_crop cc
    WHERE cc.coop_crop_id = sm.coop_crop_id
)

UNION ALL

SELECT
    'STOCK_MOVEMENT -> FROM_LOCATION',
    COUNT(*)
FROM stock_movement sm
WHERE sm.from_location_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1
    FROM storage_location sl
    WHERE sl.location_id = sm.from_location_id
)

UNION ALL

SELECT
    'STOCK_MOVEMENT -> TO_LOCATION',
    COUNT(*)
FROM stock_movement sm
WHERE sm.to_location_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1
    FROM storage_location sl
    WHERE sl.location_id = sm.to_location_id
)

UNION ALL

SELECT
    'STOCK_MOVEMENT -> SYSTEM_USER',
    COUNT(*)
FROM stock_movement sm
WHERE NOT EXISTS (
    SELECT 1
    FROM system_user u
    WHERE u.user_id = sm.recorded_by_user_id
)

UNION ALL

SELECT
    'STOCK_MOVEMENT -> RECEIPT_DETAIL',
    COUNT(*)
FROM stock_movement sm
WHERE sm.receipt_detail_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1
    FROM receipt_detail rd
    WHERE rd.receipt_detail_id = sm.receipt_detail_id
)

UNION ALL

SELECT
    'PHYSICAL_COUNT -> COOPERATIVE',
    COUNT(*)
FROM physical_stock_count pc
WHERE NOT EXISTS (
    SELECT 1
    FROM cooperative c
    WHERE c.cooperative_id = pc.cooperative_id
)

UNION ALL

SELECT
    'PHYSICAL_COUNT -> CREATOR',
    COUNT(*)
FROM physical_stock_count pc
WHERE NOT EXISTS (
    SELECT 1
    FROM system_user u
    WHERE u.user_id = pc.created_by_user_id
)

UNION ALL

SELECT
    'PHYSICAL_COUNT -> REVIEWER',
    COUNT(*)
FROM physical_stock_count pc
WHERE pc.reviewed_by_user_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1
    FROM system_user u
    WHERE u.user_id = pc.reviewed_by_user_id
)

UNION ALL

SELECT
    'COUNT_DETAIL -> PHYSICAL_COUNT',
    COUNT(*)
FROM count_detail cd
WHERE NOT EXISTS (
    SELECT 1
    FROM physical_stock_count pc
    WHERE pc.count_id = cd.count_id
)

UNION ALL

SELECT
    'COUNT_DETAIL -> STORAGE_LOCATION',
    COUNT(*)
FROM count_detail cd
WHERE NOT EXISTS (
    SELECT 1
    FROM storage_location sl
    WHERE sl.location_id = cd.location_id
)

UNION ALL

SELECT
    'COUNT_DETAIL -> COOP_CROP',
    COUNT(*)
FROM count_detail cd
WHERE NOT EXISTS (
    SELECT 1
    FROM coop_crop cc
    WHERE cc.coop_crop_id = cd.coop_crop_id
)

UNION ALL

SELECT
    'RECONCILIATION -> COUNT_DETAIL',
    COUNT(*)
FROM stock_reconciliation sr
WHERE NOT EXISTS (
    SELECT 1
    FROM count_detail cd
    WHERE cd.count_detail_id = sr.count_detail_id
)

UNION ALL

SELECT
    'RECONCILIATION -> REVIEWER',
    COUNT(*)
FROM stock_reconciliation sr
WHERE sr.reviewed_by_user_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1
    FROM system_user u
    WHERE u.user_id = sr.reviewed_by_user_id
)

UNION ALL

SELECT
    'LOSS_RECORD -> RECONCILIATION',
    COUNT(*)
FROM loss_record lr
WHERE NOT EXISTS (
    SELECT 1
    FROM stock_reconciliation sr
    WHERE sr.reconciliation_id = lr.reconciliation_id
)

UNION ALL

SELECT
    'LOSS_RECORD -> CONFIRMING_USER',
    COUNT(*)
FROM loss_record lr
WHERE NOT EXISTS (
    SELECT 1
    FROM system_user u
    WHERE u.user_id = lr.confirmed_by_user_id
)

UNION ALL

SELECT
    'AUDIT_LOG -> SYSTEM_USER',
    COUNT(*)
FROM audit_log al
WHERE NOT EXISTS (
    SELECT 1
    FROM system_user u
    WHERE u.user_id = al.user_id
)

ORDER BY relationship;


-- ============================================================
-- PART 5: CHECK CONSTRAINT STATUS
-- All project constraints should be ENABLED and VALIDATED.
-- ============================================================

PROMPT Checking constraint status...

SELECT
    constraint_type,
    status,
    validated,
    COUNT(*) AS total_constraints
FROM user_constraints
GROUP BY
    constraint_type,
    status,
    validated
ORDER BY
    constraint_type,
    status,
    validated;


PROMPT Checking for disabled or unvalidated constraints...

SELECT
    table_name,
    constraint_name,
    constraint_type,
    status,
    validated
FROM user_constraints
WHERE status <> 'ENABLED'
   OR validated <> 'VALIDATED'
ORDER BY table_name, constraint_name;


-- ============================================================
-- PART 6: VERIFY FOREIGN-KEY DELETE RULES
-- ============================================================

PROMPT Checking referential action definitions...

SELECT
    delete_rule,
    COUNT(*) AS total_foreign_keys
FROM user_constraints
WHERE constraint_type = 'R'
GROUP BY delete_rule
ORDER BY delete_rule;


SELECT
    table_name,
    constraint_name,
    r_constraint_name,
    delete_rule,
    status,
    validated
FROM user_constraints
WHERE constraint_type = 'R'
ORDER BY table_name, constraint_name;


-- ============================================================
-- PART 7: VERIFY INDEXES
-- ============================================================

PROMPT Checking manually created indexes...

SELECT
    index_name,
    table_name,
    uniqueness,
    tablespace_name,
    status
FROM user_indexes
WHERE SUBSTR(index_name, 1, 4) = 'IDX_'
ORDER BY table_name, index_name;


PROMPT Checking indexes outside HARVEST_IDX...

SELECT
    index_name,
    table_name,
    tablespace_name,
    status
FROM user_indexes
WHERE SUBSTR(index_name, 1, 4) = 'IDX_'
  AND (
        tablespace_name <> 'HARVEST_IDX'
        OR tablespace_name IS NULL
      )
ORDER BY index_name;


-- ============================================================
-- PART 8: VERIFY REPORTING VIEWS
-- ============================================================

PROMPT Checking view compilation status...

SELECT
    object_name AS view_name,
    status
FROM user_objects
WHERE object_type = 'VIEW'
  AND object_name IN (
      'VW_RECEIPT_DETAIL_REPORT',
      'VW_DAILY_RECEIPT_SUMMARY',
      'VW_LOSS_REGISTER_READONLY',
      'VW_STOCK_RECONCILIATION_DETAIL'
  )
ORDER BY object_name;


PROMPT Checking reporting view record counts...

SELECT 'VW_RECEIPT_DETAIL_REPORT' AS view_name, COUNT(*) AS total_records
FROM vw_receipt_detail_report

UNION ALL

SELECT 'VW_DAILY_RECEIPT_SUMMARY', COUNT(*)
FROM vw_daily_receipt_summary

UNION ALL

SELECT 'VW_LOSS_REGISTER_READONLY', COUNT(*)
FROM vw_loss_register_readonly

UNION ALL

SELECT 'VW_STOCK_RECONCILIATION_DETAIL', COUNT(*)
FROM vw_stock_reconciliation_detail;


-- ============================================================
-- PART 9: TEST A JOIN QUERY
-- Connect observations to plots, farmers and crops.
-- ============================================================

PROMPT Testing survey observation joins...

SELECT
    COUNT(*) AS successfully_joined_observations
FROM plot_crop_observation o
JOIN plot p
    ON p.segment_id = o.segment_id
   AND p.farmer_local_id = o.farmer_local_id
   AND p.plot_no = o.plot_no
JOIN survey_farmer f
    ON f.segment_id = p.segment_id
   AND f.farmer_local_id = p.farmer_local_id
JOIN crop c
    ON c.crop_id = o.crop_id;


-- ============================================================
-- PART 10: TEST GROUP BY AND AGGREGATION
-- Summarize observations by crop category.
-- ============================================================

PROMPT Testing GROUP BY reporting...

SELECT
    cc.category_name,
    COUNT(o.source_observation_id) AS total_observations,
    COUNT(DISTINCT o.source_crop_name_specification)
        AS distinct_crop_specifications
FROM crop_category cc
JOIN crop c
    ON c.category_id = cc.category_id
JOIN plot_crop_observation o
    ON o.crop_id = c.crop_id
GROUP BY cc.category_name
ORDER BY total_observations DESC;


-- ============================================================
-- PART 11: TEST A SUBQUERY
-- Find crop options with more observations than the average.
-- ============================================================

PROMPT Testing subquery reporting...

SELECT
    c.source_crop_name,
    COUNT(o.source_observation_id) AS total_observations
FROM crop c
JOIN plot_crop_observation o
    ON o.crop_id = c.crop_id
GROUP BY c.crop_id, c.source_crop_name
HAVING COUNT(o.source_observation_id) > (
    SELECT AVG(crop_observation_count)
    FROM (
        SELECT COUNT(*) AS crop_observation_count
        FROM plot_crop_observation
        GROUP BY crop_id
    )
)
ORDER BY total_observations DESC;


-- ============================================================
-- PART 12: VERIFY DUPLICATE SOURCE OBSERVATION IDS
-- ============================================================

PROMPT Checking duplicate source observation identifiers...

SELECT
    source_observation_id,
    COUNT(*) AS total_records
FROM plot_crop_observation
GROUP BY source_observation_id
HAVING COUNT(*) > 1;


-- ============================================================
-- PART 13: FINAL VALIDATION SUMMARY
-- ============================================================

PROMPT Final validation summary...

SELECT
    'Source observation count matches target' AS validation_item,
    CASE
        WHEN (SELECT COUNT(*) FROM stg_nisr_season_b_raw)
           = (SELECT COUNT(*) FROM plot_crop_observation)
        THEN 'PASS'
        ELSE 'REVIEW'
    END AS result
FROM dual

UNION ALL

SELECT
    'All constraints enabled and validated',
    CASE
        WHEN (
            SELECT COUNT(*)
            FROM user_constraints
            WHERE status <> 'ENABLED'
               OR validated <> 'VALIDATED'
        ) = 0
        THEN 'PASS'
        ELSE 'REVIEW'
    END
FROM dual

UNION ALL

SELECT
    'No duplicate observation identifiers',
    CASE
        WHEN (
            SELECT COUNT(*)
            FROM (
                SELECT source_observation_id
                FROM plot_crop_observation
                GROUP BY source_observation_id
                HAVING COUNT(*) > 1
            )
        ) = 0
        THEN 'PASS'
        ELSE 'REVIEW'
    END
FROM dual

UNION ALL

SELECT
    'All four reporting views are valid',
    CASE
        WHEN (
            SELECT COUNT(*)
            FROM user_objects
            WHERE object_type = 'VIEW'
              AND status = 'VALID'
              AND object_name IN (
                  'VW_RECEIPT_DETAIL_REPORT',
                  'VW_DAILY_RECEIPT_SUMMARY',
                  'VW_LOSS_REGISTER_READONLY',
                  'VW_STOCK_RECONCILIATION_DETAIL'
              )
        ) = 4
        THEN 'PASS'
        ELSE 'REVIEW'
    END
FROM dual;


PROMPT ================================================
PROMPT DATA VALIDATION SCRIPT COMPLETED
PROMPT ================================================

-- ============================================================
-- END OF SCRIPT
-- ============================================================
