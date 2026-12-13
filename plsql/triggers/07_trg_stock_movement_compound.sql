
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase: VI - Advanced Programming and Auditing
-- Object: TRG_STOCK_MOVEMENT_COMPOUND
-- Purpose: Enforce restrictions and audit stock movements.
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- ============================================================

CREATE OR REPLACE TRIGGER trg_stock_movement_compound
FOR INSERT OR UPDATE OR DELETE
ON stock_movement
COMPOUND TRIGGER

    -- Shared state across the trigger sections.
    g_affected_rows PLS_INTEGER := 0;
    g_operation VARCHAR2(10);


    -- ========================================================
    -- SECTION 1: BEFORE STATEMENT
    -- Enforce weekday and public holiday restrictions.
    -- ========================================================

    BEFORE STATEMENT IS
    BEGIN
        g_affected_rows := 0;

        IF INSERTING THEN
            g_operation := 'INSERT';

        ELSIF UPDATING THEN
            g_operation := 'UPDATE';

        ELSIF DELETING THEN
            g_operation := 'DELETE';

        END IF;

        pr_enforce_dml_rule(
            p_table_name => 'STOCK_MOVEMENT',
            p_operation_type => g_operation
        );

    END BEFORE STATEMENT;


    -- ========================================================
    -- SECTION 2: AFTER EACH ROW
    -- Count every affected stock movement row.
    -- ========================================================

    AFTER EACH ROW IS
    BEGIN
        g_affected_rows := g_affected_rows + 1;

    END AFTER EACH ROW;


    -- ========================================================
    -- SECTION 3: AFTER STATEMENT
    -- Record the successful operation and row count.
    -- ========================================================

    AFTER STATEMENT IS
    BEGIN
        pr_log_security_attempt(
            p_table_name => 'STOCK_MOVEMENT',
            p_operation_type => g_operation,
            p_result => 'ALLOWED',
            p_details =>
                'Stock movement statement completed successfully. '
                || 'Rows affected: '
                || TO_CHAR(g_affected_rows)
        );

    END AFTER STATEMENT;


END trg_stock_movement_compound;
/

SHOW ERRORS TRIGGER trg_stock_movement_compound;


-- ============================================================
-- VERIFY COMPOUND TRIGGER
-- ============================================================

SELECT
    trigger_name,
    trigger_type,
    triggering_event,
    table_name,
    status
FROM user_triggers
WHERE trigger_name = 'TRG_STOCK_MOVEMENT_COMPOUND';
