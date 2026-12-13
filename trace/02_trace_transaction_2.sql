/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: SQL Trace - Transaction 2
*/

-- Enable SQL tracing.
ALTER SESSION SET SQL_TRACE = TRUE;

-- Transaction 2: Count detailed receipt report records.
SELECT
    COUNT(*) AS report_rows
FROM JABO_ADMIN.VW_RECEIPT_DETAIL_REPORT;

-- Disable SQL tracing.
ALTER SESSION SET SQL_TRACE = FALSE;

-- Retrieve the trace file location.
SELECT
    VALUE AS trace_file_location
FROM V$DIAG_INFO
WHERE NAME = 'Default Trace File';


SELECT COUNT(*) AS report_rows
FROM JABO_ADMIN.VW_RECEIPT_DETAIL_REPORT;