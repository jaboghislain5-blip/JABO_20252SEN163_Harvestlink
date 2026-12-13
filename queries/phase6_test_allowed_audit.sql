/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: Test Allowed DML Auditing
*/

-- Test 1: Attempt an UPDATE on PRODUCE_RECEIPT.
-- WHERE 1 = 0 ensures that no actual records are modified.
UPDATE produce_receipt
SET receipt_id = receipt_id
WHERE 1 = 0;

-- Test 2: Attempt an UPDATE on STOCK_MOVEMENT.
UPDATE stock_movement
SET movement_id = movement_id
WHERE 1 = 0;

-- Check the audit records created by both triggers.
SELECT
    security_audit_id,
    database_username,
    application_user,
    TO_CHAR(event_timestamp, 'YYYY-MM-DD HH24:MI:SS') AS event_time,
    table_name,
    operation_type,
    result,
    details
FROM security_audit_log
WHERE table_name IN ('PRODUCE_RECEIPT', 'STOCK_MOVEMENT')
ORDER BY security_audit_id DESC;