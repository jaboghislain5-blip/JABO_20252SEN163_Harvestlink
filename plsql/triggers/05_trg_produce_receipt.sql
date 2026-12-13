
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase: VI - Advanced Programming and Auditing
-- Purpose: Protect and audit PRODUCE_RECEIPT operations.
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- ============================================================


-- ============================================================
-- TRIGGER 1: BEFORE STATEMENT DML GUARD
-- Blocks INSERT, UPDATE and DELETE on restricted dates.
-- ============================================================

CREATE OR REPLACE TRIGGER trg_receipt_dml_guard
BEFORE INSERT OR UPDATE OR DELETE
ON produce_receipt
BEGIN

    IF INSERTING THEN

        pr_enforce_dml_rule(
            'PRODUCE_RECEIPT',
            'INSERT'
        );

    ELSIF UPDATING THEN

        pr_enforce_dml_rule(
            'PRODUCE_RECEIPT',
            'UPDATE'
        );

    ELSIF DELETING THEN

        pr_enforce_dml_rule(
            'PRODUCE_RECEIPT',
            'DELETE'
        );

    END IF;

END trg_receipt_dml_guard;
/

SHOW ERRORS TRIGGER trg_receipt_dml_guard;


-- ============================================================
-- TRIGGER 2: AFTER STATEMENT SUCCESS AUDIT
-- Records operations that passed the date restriction.
-- ============================================================

CREATE OR REPLACE TRIGGER trg_receipt_dml_audit
AFTER INSERT OR UPDATE OR DELETE
ON produce_receipt
BEGIN

    IF INSERTING THEN

        pr_log_security_attempt(
            p_table_name => 'PRODUCE_RECEIPT',
            p_operation_type => 'INSERT',
            p_result => 'ALLOWED',
            p_details => 'Receipt INSERT statement completed successfully.'
        );

    ELSIF UPDATING THEN

        pr_log_security_attempt(
            p_table_name => 'PRODUCE_RECEIPT',
            p_operation_type => 'UPDATE',
            p_result => 'ALLOWED',
            p_details => 'Receipt UPDATE statement completed successfully.'
        );

    ELSIF DELETING THEN

        pr_log_security_attempt(
            p_table_name => 'PRODUCE_RECEIPT',
            p_operation_type => 'DELETE',
            p_result => 'ALLOWED',
            p_details => 'Receipt DELETE statement completed successfully.'
        );

    END IF;

END trg_receipt_dml_audit;
/

SHOW ERRORS TRIGGER trg_receipt_dml_audit;


-- ============================================================
-- VERIFY TRIGGER STATUS
-- ============================================================

SELECT
    trigger_name,
    triggering_event,
    status
FROM user_triggers
WHERE trigger_name IN (
    'TRG_RECEIPT_DML_GUARD',
    'TRG_RECEIPT_DML_AUDIT'
)
ORDER BY trigger_name;
