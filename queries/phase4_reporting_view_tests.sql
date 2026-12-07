-- ============================================================
-- HARVESTLINK RWANDA
-- PHASE IV: REPORTING VIEW TESTS
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- ============================================================

-- Confirm the active PDB
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS CURRENT_PDB
FROM DUAL;

-- Verify all four reporting views
SELECT 'Receipt Detail Report' AS VIEW_NAME, COUNT(*) AS ROW_COUNT
FROM vw_receipt_detail_report
UNION ALL
SELECT 'Daily Receipt Summary', COUNT(*)
FROM vw_daily_receipt_summary
UNION ALL
SELECT 'Loss Register', COUNT(*)
FROM vw_loss_register_readonly
UNION ALL
SELECT 'Stock Reconciliation Detail', COUNT(*)
FROM vw_stock_reconciliation_detail;

-- Inspect receipt detail report
SELECT *
FROM vw_receipt_detail_report
FETCH FIRST 10 ROWS ONLY;

-- Inspect daily receipt summary
SELECT *
FROM vw_daily_receipt_summary
FETCH FIRST 10 ROWS ONLY;

-- Inspect loss register
SELECT *
FROM vw_loss_register_readonly;

-- Inspect stock reconciliation detail
SELECT *
FROM vw_stock_reconciliation_detail
FETCH FIRST 10 ROWS ONLY;