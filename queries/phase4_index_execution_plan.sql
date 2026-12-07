-- ============================================================
-- Script: phase4_index_execution_plan.sql
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- Purpose: Compare execution plans before and after indexing.
-- ============================================================

SET PAGESIZE 100;
SET LINESIZE 150;

-- Verify the active PDB
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS current_pdb
FROM dual;

-- BEFORE INDEX
PROMPT ========================================
PROMPT EXECUTION PLAN BEFORE INDEX
PROMPT ========================================

SELECT *
FROM TABLE(
    DBMS_XPLAN.DISPLAY(
        NULL,
        'PHASE4_BEFORE',
        'BASIC +PREDICATE'
    )
);

-- AFTER INDEX
PROMPT ========================================
PROMPT EXECUTION PLAN AFTER INDEX
PROMPT ========================================

SELECT *
FROM TABLE(
    DBMS_XPLAN.DISPLAY(
        NULL,
        'PHASE4_AFTER',
        'BASIC +PREDICATE'
    )
);

-- Verify the restored index
SELECT
    index_name,
    table_name,
    tablespace_name,
    status
FROM user_indexes
WHERE index_name = 'IDX_PLOT_CROP_OBS_CROP_ID';

-- ============================================================
-- END OF SCRIPT
-- ============================================================