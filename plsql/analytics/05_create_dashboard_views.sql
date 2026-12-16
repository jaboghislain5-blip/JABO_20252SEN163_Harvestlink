
/*
Project: HarvestLink Rwanda
Student: JABO Ghislain
Student ID: 20252SEN163
Group: I
Course: INSY 8311 - Database Development with PL/SQL
Phase VII: Power BI Dashboard Views

Purpose:
Create aggregated, read-only reporting views for Power BI.
These views avoid exposing individual member and staff details.

Note:
Current operational demonstration records are synthetic.
*/

-- =====================================================
-- 1. DAILY RECEIPT TRENDS
-- =====================================================

CREATE OR REPLACE VIEW VW_DASHBOARD_RECEIPT_TRENDS AS
SELECT
    TRUNC(RECEIPT_DAY) AS RECEIPT_DAY,
    COOPERATIVE_ID,
    CROP_NAME,
    SUM(TOTAL_RECEIPTS) AS TOTAL_RECEIPTS,
    SUM(TOTAL_RECEIPT_LINES) AS TOTAL_RECEIPT_LINES,
    SUM(TOTAL_QUANTITY_RECEIVED) AS TOTAL_QUANTITY_RECEIVED
FROM VW_DAILY_RECEIPT_SUMMARY
GROUP BY
    TRUNC(RECEIPT_DAY),
    COOPERATIVE_ID,
    CROP_NAME;


-- =====================================================
-- 2. CROP LOSS SUMMARY
-- =====================================================

CREATE OR REPLACE VIEW VW_DASHBOARD_LOSS_SUMMARY AS
SELECT
    CROP_NAME,
    COUNT(*) AS TOTAL_LOSS_RECORDS,
    SUM(LOSS_QUANTITY) AS TOTAL_LOSS_QUANTITY
FROM VW_LOSS_REGISTER_READONLY
GROUP BY CROP_NAME;


-- =====================================================
-- 3. STOCK RECONCILIATION SUMMARY
-- =====================================================

CREATE OR REPLACE VIEW VW_DASHBOARD_RECONCILIATION AS
SELECT
    CROP_NAME,
    COUNT(*) AS COUNT_DETAIL_LINES,
    COUNT(DISTINCT COUNT_NUMBER) AS COUNT_SESSIONS,
    SUM(COUNTED_QUANTITY) AS TOTAL_COUNTED_QUANTITY,
    SUM(BOOK_QUANTITY_SNAPSHOT) AS TOTAL_BOOK_QUANTITY,
    SUM(VARIANCE_QUANTITY) AS NET_VARIANCE,
    SUM(
        CASE
            WHEN NVL(VARIANCE_QUANTITY, 0) <> 0 THEN 1
            ELSE 0
        END
    ) AS DISCREPANCY_LINES
FROM VW_STOCK_RECONCILIATION_DETAIL
GROUP BY CROP_NAME;


-- =====================================================
-- 4. OVERALL DASHBOARD KPIs
-- =====================================================

CREATE OR REPLACE VIEW VW_DASHBOARD_KPI AS
SELECT
    NVL((
        SELECT SUM(TOTAL_RECEIPTS)
        FROM VW_DASHBOARD_RECEIPT_TRENDS
    ), 0) AS TOTAL_RECEIPTS,

    NVL((
        SELECT SUM(TOTAL_RECEIPT_LINES)
        FROM VW_DASHBOARD_RECEIPT_TRENDS
    ), 0) AS TOTAL_RECEIPT_LINES,

    NVL((
        SELECT SUM(TOTAL_QUANTITY_RECEIVED)
        FROM VW_DASHBOARD_RECEIPT_TRENDS
    ), 0) AS TOTAL_QUANTITY_RECEIVED,

    NVL((
        SELECT SUM(TOTAL_LOSS_QUANTITY)
        FROM VW_DASHBOARD_LOSS_SUMMARY
    ), 0) AS TOTAL_LOSS_QUANTITY,

    NVL((
        SELECT SUM(COUNT_DETAIL_LINES)
        FROM VW_DASHBOARD_RECONCILIATION
    ), 0) AS TOTAL_COUNT_DETAIL_LINES,

    NVL((
        SELECT SUM(NET_VARIANCE)
        FROM VW_DASHBOARD_RECONCILIATION
    ), 0) AS TOTAL_NET_VARIANCE

FROM DUAL;
