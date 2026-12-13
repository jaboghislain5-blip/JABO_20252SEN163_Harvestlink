
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase: VI - Advanced Programming and Auditing
-- Object: PR_ENFORCE_DML_RULE
-- Purpose: Enforce weekday and public holiday restrictions.
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- ============================================================

CREATE OR REPLACE PROCEDURE pr_enforce_dml_rule (
    p_table_name IN security_audit_log.table_name%TYPE,
    p_operation_type IN security_audit_log.operation_type%TYPE
)
IS
    v_decision VARCHAR2(200);

BEGIN
    -- ========================================================
    -- STEP 1: VALIDATE INPUTS
    -- ========================================================

    IF p_table_name IS NULL
       OR p_operation_type IS NULL THEN

        RAISE_APPLICATION_ERROR(
            -20761,
            'Table name and operation type are required.'
        );
    END IF;

    IF UPPER(TRIM(p_operation_type))
       NOT IN ('INSERT', 'UPDATE', 'DELETE') THEN

        RAISE_APPLICATION_ERROR(
            -20762,
            'Invalid DML operation type.'
        );
    END IF;


    -- ========================================================
    -- STEP 2: CHECK THE CURRENT DATE
    -- ========================================================

    v_decision := fn_check_dml_restriction;


    -- ========================================================
    -- STEP 3: DENY RESTRICTED OPERATIONS
    -- ========================================================

    IF v_decision <> 'ALLOWED_WEEKEND' THEN

        -- Record the denied attempt independently.
        pr_log_security_attempt(
            p_table_name => p_table_name,
            p_operation_type => UPPER(TRIM(p_operation_type)),
            p_result => 'DENIED',
            p_details =>
                'Operation blocked by date restriction: '
                || v_decision
        );

        -- Cancel the employee's attempted operation.
        RAISE_APPLICATION_ERROR(
            -20763,
            'ACCESS DENIED: '
            || UPPER(TRIM(p_operation_type))
            || ' on '
            || UPPER(TRIM(p_table_name))
            || ' is not permitted today. '
            || v_decision
            || '. Employees may modify records only on weekends that are not public holidays.'
        );

    END IF;


    -- Allowed operations are logged by AFTER triggers.
    -- This procedure does not log ALLOWED prematurely.


EXCEPTION

    WHEN OTHERS THEN

        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;

        RAISE_APPLICATION_ERROR(
            -20769,
            'PR_ENFORCE_DML_RULE failed: ' || SQLERRM
        );

END pr_enforce_dml_rule;
/

SHOW ERRORS PROCEDURE pr_enforce_dml_rule;
