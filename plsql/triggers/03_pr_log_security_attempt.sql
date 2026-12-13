
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase: VI - Advanced Programming and Auditing
-- Object: PR_LOG_SECURITY_ATTEMPT
-- Purpose: Independently save allowed and denied DML attempts.
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- ============================================================

CREATE OR REPLACE PROCEDURE pr_log_security_attempt (
    p_table_name IN security_audit_log.table_name%TYPE,
    p_operation_type IN security_audit_log.operation_type%TYPE,
    p_result IN security_audit_log.result%TYPE,
    p_details IN security_audit_log.details%TYPE DEFAULT NULL
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;

BEGIN
    -- Validate required information.
    IF p_table_name IS NULL
       OR p_operation_type IS NULL
       OR p_result IS NULL THEN

        RAISE_APPLICATION_ERROR(
            -20751,
            'Table name, operation and result are required.'
        );
    END IF;

    -- Independently record the security event.
    INSERT INTO security_audit_log (
        database_username,
        application_user,
        event_timestamp,
        table_name,
        operation_type,
        result,
        session_id,
        details
    )
    VALUES (
        SYS_CONTEXT('USERENV', 'SESSION_USER'),

        NVL(
            SYS_CONTEXT('USERENV', 'CLIENT_IDENTIFIER'),
            SYS_CONTEXT('USERENV', 'SESSION_USER')
        ),

        SYSTIMESTAMP,

        UPPER(TRIM(p_table_name)),
        UPPER(TRIM(p_operation_type)),
        UPPER(TRIM(p_result)),

        SYS_CONTEXT('USERENV', 'SID'),

        p_details
    );

    -- Commit the audit record independently.
    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;

        RAISE_APPLICATION_ERROR(
            -20759,
            'Security audit logging failed: ' || SQLERRM
        );

END pr_log_security_attempt;
/

SHOW ERRORS PROCEDURE pr_log_security_attempt;
