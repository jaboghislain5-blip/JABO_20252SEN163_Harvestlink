/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: Security Audit Queries
*/

-- 1. Display the most recent audit records.
SELECT
    security_audit_id,
    database_username,
    application_user,
    event_timestamp,
    table_name,
    operation_type,
    result,
    details
FROM security_audit_log
ORDER BY security_audit_id DESC;


-- 2. Display all denied operations.
SELECT
    security_audit_id,
    database_username,
    application_user,
    event_timestamp,
    table_name,
    operation_type,
    details
FROM security_audit_log
WHERE result = 'DENIED'
ORDER BY event_timestamp DESC;


-- 3. Count operations by table and result.
SELECT
    table_name,
    operation_type,
    result,
    COUNT(*) AS total_attempts
FROM security_audit_log
GROUP BY table_name, operation_type, result
ORDER BY table_name, operation_type, result;


-- 4. Display activity by database user.
SELECT
    database_username,
    COUNT(*) AS total_attempts,
    SUM(CASE WHEN result = 'ALLOWED' THEN 1 ELSE 0 END)
        AS allowed_attempts,
    SUM(CASE WHEN result = 'DENIED' THEN 1 ELSE 0 END)
        AS denied_attempts
FROM security_audit_log
GROUP BY database_username
ORDER BY database_username;


-- 5. Display today's security activity.
SELECT
    table_name,
    operation_type,
    result,
    COUNT(*) AS total_attempts
FROM security_audit_log
WHERE event_timestamp >= TRUNC(SYSDATE)
  AND event_timestamp < TRUNC(SYSDATE) + 1
GROUP BY table_name, operation_type, result
ORDER BY table_name, operation_type, result;