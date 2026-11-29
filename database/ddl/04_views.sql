-- ============================================================
-- Script: 04_views.sql
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda
-- Course: INSY 8311 - Database Development with PL/SQL
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- Purpose: Create reporting and protected database views.
-- ============================================================

SET DEFINE OFF;

PROMPT Creating HarvestLink Rwanda reporting views...


-- ============================================================
-- VIEW 1: RECEIPT DETAIL REPORT
-- Combines receipt, cooperative, member, crop and user data.
-- ============================================================

CREATE OR REPLACE VIEW vw_receipt_detail_report AS
SELECT
    pr.receipt_id,
    pr.receipt_number,
    pr.received_at,
    pr.receipt_status,

    c.cooperative_id,
    c.cooperative_name,

    cm.member_id,
    cm.member_code,
    cm.member_name,

    rd.receipt_detail_id,
    cc.coop_crop_id,
    cc.crop_name,

    rd.accepted_quantity,
    rd.unit_of_measure,
    rd.quality_note,

    su.username AS received_by_username,
    su.display_name AS received_by_name

FROM produce_receipt pr
JOIN cooperative c
    ON pr.cooperative_id = c.cooperative_id
JOIN cooperative_member cm
    ON pr.member_id = cm.member_id
JOIN receipt_detail rd
    ON pr.receipt_id = rd.receipt_id
JOIN coop_crop cc
    ON rd.coop_crop_id = cc.coop_crop_id
JOIN system_user su
    ON pr.received_by_user_id = su.user_id;


-- ============================================================
-- VIEW 2: DAILY RECEIPT SUMMARY
-- Uses GROUP BY to summarize accepted quantities.
-- ============================================================

CREATE OR REPLACE VIEW vw_daily_receipt_summary AS
SELECT
    TRUNC(CAST(pr.received_at AS DATE)) AS receipt_day,

    c.cooperative_id,
    c.cooperative_name,

    cc.coop_crop_id,
    cc.crop_name,

    COUNT(DISTINCT pr.receipt_id) AS total_receipts,
    COUNT(rd.receipt_detail_id) AS total_receipt_lines,

    SUM(rd.accepted_quantity) AS total_quantity_received

FROM produce_receipt pr
JOIN cooperative c
    ON pr.cooperative_id = c.cooperative_id
JOIN receipt_detail rd
    ON pr.receipt_id = rd.receipt_id
JOIN coop_crop cc
    ON rd.coop_crop_id = cc.coop_crop_id

GROUP BY
    TRUNC(CAST(pr.received_at AS DATE)),
    c.cooperative_id,
    c.cooperative_name,
    cc.coop_crop_id,
    cc.crop_name;


-- ============================================================
-- VIEW 3: LOSS REGISTER (READ ONLY)
-- Displays confirmed loss records and their supporting details.
-- WITH READ ONLY protects the view from DML operations.
-- ============================================================

CREATE OR REPLACE VIEW vw_loss_register_readonly AS
SELECT
    lr.loss_id,

    psc.cooperative_id,
    psc.count_number,

    sr.reconciliation_id,

    cc.crop_name,

    sl.location_code,
    sl.location_name,

    lr.loss_quantity,
    lr.unit_of_measure,
    lr.loss_reason,
    lr.confirmed_at,

    su.username AS confirmed_by_username,
    su.display_name AS confirmed_by_name,

    sr.investigation_findings

FROM loss_record lr
JOIN stock_reconciliation sr
    ON lr.reconciliation_id = sr.reconciliation_id
JOIN count_detail cd
    ON sr.count_detail_id = cd.count_detail_id
JOIN physical_stock_count psc
    ON cd.count_id = psc.count_id
JOIN coop_crop cc
    ON cd.coop_crop_id = cc.coop_crop_id
JOIN storage_location sl
    ON cd.location_id = sl.location_id
JOIN system_user su
    ON lr.confirmed_by_user_id = su.user_id

WITH READ ONLY;


-- ============================================================
-- VIEW 4: STOCK RECONCILIATION DETAIL
-- Calculates variance between physical and book quantities.
-- ============================================================

CREATE OR REPLACE VIEW vw_stock_reconciliation_detail AS
SELECT
    sr.reconciliation_id,

    psc.cooperative_id,
    psc.count_number,
    psc.counted_at,

    cd.count_detail_id,

    cc.coop_crop_id,
    cc.crop_name,

    sl.location_id,
    sl.location_code,
    sl.location_name,

    cd.counted_quantity,
    cd.unit_of_measure,

    sr.book_quantity_snapshot,

    (cd.counted_quantity - sr.book_quantity_snapshot)
        AS variance_quantity,

    sr.discrepancy_status,
    sr.investigation_status,
    sr.loss_confirmed,

    sr.investigation_findings,
    sr.reviewed_by_user_id,
    sr.reviewed_at

FROM stock_reconciliation sr
JOIN count_detail cd
    ON sr.count_detail_id = cd.count_detail_id
JOIN physical_stock_count psc
    ON cd.count_id = psc.count_id
JOIN coop_crop cc
    ON cd.coop_crop_id = cc.coop_crop_id
JOIN storage_location sl
    ON cd.location_id = sl.location_id;


-- ============================================================
-- END OF SCRIPT
-- ============================================================

PROMPT All four HarvestLink Rwanda views have been created.

SELECT view_name
FROM user_views
WHERE view_name IN (
    'VW_RECEIPT_DETAIL_REPORT',
    'VW_DAILY_RECEIPT_SUMMARY',
    'VW_LOSS_REGISTER_READONLY',
    'VW_STOCK_RECONCILIATION_DETAIL'
)
ORDER BY view_name;

SELECT * FROM vw_receipt_detail_report;

SELECT * FROM vw_daily_receipt_summary;

SELECT * FROM vw_loss_register_readonly;

SELECT * FROM vw_stock_reconciliation_detail;