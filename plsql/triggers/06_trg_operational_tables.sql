
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase: VI - Advanced Programming and Auditing
-- Purpose: Protect and audit operational tables.
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- ============================================================


-- ============================================================
-- 1. RECEIPT_DETAIL
-- ============================================================

CREATE OR REPLACE TRIGGER trg_receipt_detail_guard
BEFORE INSERT OR UPDATE OR DELETE
ON receipt_detail
BEGIN
    IF INSERTING THEN
        pr_enforce_dml_rule('RECEIPT_DETAIL', 'INSERT');
    ELSIF UPDATING THEN
        pr_enforce_dml_rule('RECEIPT_DETAIL', 'UPDATE');
    ELSIF DELETING THEN
        pr_enforce_dml_rule('RECEIPT_DETAIL', 'DELETE');
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_receipt_detail_guard;


CREATE OR REPLACE TRIGGER trg_receipt_detail_audit
AFTER INSERT OR UPDATE OR DELETE
ON receipt_detail
BEGIN
    IF INSERTING THEN
        pr_log_security_attempt(
            'RECEIPT_DETAIL', 'INSERT', 'ALLOWED',
            'Receipt detail INSERT completed successfully.'
        );
    ELSIF UPDATING THEN
        pr_log_security_attempt(
            'RECEIPT_DETAIL', 'UPDATE', 'ALLOWED',
            'Receipt detail UPDATE completed successfully.'
        );
    ELSIF DELETING THEN
        pr_log_security_attempt(
            'RECEIPT_DETAIL', 'DELETE', 'ALLOWED',
            'Receipt detail DELETE completed successfully.'
        );
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_receipt_detail_audit;


-- ============================================================
-- 2. PHYSICAL_STOCK_COUNT
-- ============================================================

CREATE OR REPLACE TRIGGER trg_physical_count_guard
BEFORE INSERT OR UPDATE OR DELETE
ON physical_stock_count
BEGIN
    IF INSERTING THEN
        pr_enforce_dml_rule('PHYSICAL_STOCK_COUNT', 'INSERT');
    ELSIF UPDATING THEN
        pr_enforce_dml_rule('PHYSICAL_STOCK_COUNT', 'UPDATE');
    ELSIF DELETING THEN
        pr_enforce_dml_rule('PHYSICAL_STOCK_COUNT', 'DELETE');
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_physical_count_guard;


CREATE OR REPLACE TRIGGER trg_physical_count_audit
AFTER INSERT OR UPDATE OR DELETE
ON physical_stock_count
BEGIN
    IF INSERTING THEN
        pr_log_security_attempt(
            'PHYSICAL_STOCK_COUNT', 'INSERT', 'ALLOWED',
            'Physical stock count INSERT completed successfully.'
        );
    ELSIF UPDATING THEN
        pr_log_security_attempt(
            'PHYSICAL_STOCK_COUNT', 'UPDATE', 'ALLOWED',
            'Physical stock count UPDATE completed successfully.'
        );
    ELSIF DELETING THEN
        pr_log_security_attempt(
            'PHYSICAL_STOCK_COUNT', 'DELETE', 'ALLOWED',
            'Physical stock count DELETE completed successfully.'
        );
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_physical_count_audit;


-- ============================================================
-- 3. COUNT_DETAIL
-- ============================================================

CREATE OR REPLACE TRIGGER trg_count_detail_guard
BEFORE INSERT OR UPDATE OR DELETE
ON count_detail
BEGIN
    IF INSERTING THEN
        pr_enforce_dml_rule('COUNT_DETAIL', 'INSERT');
    ELSIF UPDATING THEN
        pr_enforce_dml_rule('COUNT_DETAIL', 'UPDATE');
    ELSIF DELETING THEN
        pr_enforce_dml_rule('COUNT_DETAIL', 'DELETE');
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_count_detail_guard;


CREATE OR REPLACE TRIGGER trg_count_detail_audit
AFTER INSERT OR UPDATE OR DELETE
ON count_detail
BEGIN
    IF INSERTING THEN
        pr_log_security_attempt(
            'COUNT_DETAIL', 'INSERT', 'ALLOWED',
            'Count detail INSERT completed successfully.'
        );
    ELSIF UPDATING THEN
        pr_log_security_attempt(
            'COUNT_DETAIL', 'UPDATE', 'ALLOWED',
            'Count detail UPDATE completed successfully.'
        );
    ELSIF DELETING THEN
        pr_log_security_attempt(
            'COUNT_DETAIL', 'DELETE', 'ALLOWED',
            'Count detail DELETE completed successfully.'
        );
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_count_detail_audit;


-- ============================================================
-- 4. STOCK_RECONCILIATION
-- ============================================================

CREATE OR REPLACE TRIGGER trg_reconciliation_guard
BEFORE INSERT OR UPDATE OR DELETE
ON stock_reconciliation
BEGIN
    IF INSERTING THEN
        pr_enforce_dml_rule('STOCK_RECONCILIATION', 'INSERT');
    ELSIF UPDATING THEN
        pr_enforce_dml_rule('STOCK_RECONCILIATION', 'UPDATE');
    ELSIF DELETING THEN
        pr_enforce_dml_rule('STOCK_RECONCILIATION', 'DELETE');
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_reconciliation_guard;


CREATE OR REPLACE TRIGGER trg_reconciliation_audit
AFTER INSERT OR UPDATE OR DELETE
ON stock_reconciliation
BEGIN
    IF INSERTING THEN
        pr_log_security_attempt(
            'STOCK_RECONCILIATION', 'INSERT', 'ALLOWED',
            'Stock reconciliation INSERT completed successfully.'
        );
    ELSIF UPDATING THEN
        pr_log_security_attempt(
            'STOCK_RECONCILIATION', 'UPDATE', 'ALLOWED',
            'Stock reconciliation UPDATE completed successfully.'
        );
    ELSIF DELETING THEN
        pr_log_security_attempt(
            'STOCK_RECONCILIATION', 'DELETE', 'ALLOWED',
            'Stock reconciliation DELETE completed successfully.'
        );
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_reconciliation_audit;


-- ============================================================
-- 5. LOSS_RECORD
-- ============================================================

CREATE OR REPLACE TRIGGER trg_loss_record_guard
BEFORE INSERT OR UPDATE OR DELETE
ON loss_record
BEGIN
    IF INSERTING THEN
        pr_enforce_dml_rule('LOSS_RECORD', 'INSERT');
    ELSIF UPDATING THEN
        pr_enforce_dml_rule('LOSS_RECORD', 'UPDATE');
    ELSIF DELETING THEN
        pr_enforce_dml_rule('LOSS_RECORD', 'DELETE');
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_loss_record_guard;


CREATE OR REPLACE TRIGGER trg_loss_record_audit
AFTER INSERT OR UPDATE OR DELETE
ON loss_record
BEGIN
    IF INSERTING THEN
        pr_log_security_attempt(
            'LOSS_RECORD', 'INSERT', 'ALLOWED',
            'Loss record INSERT completed successfully.'
        );
    ELSIF UPDATING THEN
        pr_log_security_attempt(
            'LOSS_RECORD', 'UPDATE', 'ALLOWED',
            'Loss record UPDATE completed successfully.'
        );
    ELSIF DELETING THEN
        pr_log_security_attempt(
            'LOSS_RECORD', 'DELETE', 'ALLOWED',
            'Loss record DELETE completed successfully.'
        );
    END IF;
END;
/

SHOW ERRORS TRIGGER trg_loss_record_audit;


-- ============================================================
-- 6. VERIFY SIMPLE TRIGGER STATUS
-- ============================================================

SELECT
    trigger_name,
    table_name,
    triggering_event,
    status
FROM user_triggers
WHERE trigger_name IN (
    'TRG_RECEIPT_DETAIL_GUARD',
    'TRG_RECEIPT_DETAIL_AUDIT',
    'TRG_PHYSICAL_COUNT_GUARD',
    'TRG_PHYSICAL_COUNT_AUDIT',
    'TRG_COUNT_DETAIL_GUARD',
    'TRG_COUNT_DETAIL_AUDIT',
    'TRG_RECONCILIATION_GUARD',
    'TRG_RECONCILIATION_AUDIT',
    'TRG_LOSS_RECORD_GUARD',
    'TRG_LOSS_RECORD_AUDIT'
)
ORDER BY table_name, trigger_name;


-- ============================================================
-- END OF SIMPLE TRIGGERS
-- ============================================================

PROMPT Remaining simple triggers created.
