/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: SQL Trace - Transaction 1
*/

-- Enable SQL tracing for this session.
ALTER SESSION SET SQL_TRACE = TRUE;

-- Transaction 1: Simple receipt count.
SELECT
    COUNT(*) AS total_receipts
FROM JABO_ADMIN.PRODUCE_RECEIPT;

-- Disable SQL tracing immediately after the test.
ALTER SESSION SET SQL_TRACE = FALSE;

-- Find the generated trace file.
SELECT
    VALUE AS trace_file_location
FROM V$DIAG_INFO
WHERE NAME = 'Default Trace File';
