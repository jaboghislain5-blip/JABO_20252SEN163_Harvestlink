
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Analytics: CUMULATIVE RECEIVED QUANTITY
-- Business Question:
-- How much produce has each cooperative received
-- cumulatively for every crop over time?
-- ============================================================

WITH daily_receipts AS (
    SELECT
        receipt_day,
        cooperative_id,
        cooperative_name,
        coop_crop_id,
        crop_name,
        total_quantity_received

    FROM vw_daily_receipt_summary
)

SELECT
    cooperative_name,
    crop_name,
    receipt_day,
    total_quantity_received,

    SUM(total_quantity_received) OVER (
        PARTITION BY cooperative_id, coop_crop_id
        ORDER BY receipt_day
        ROWS BETWEEN UNBOUNDED PRECEDING
                 AND CURRENT ROW
    ) AS cumulative_quantity_received

FROM daily_receipts

ORDER BY
    cooperative_name,
    crop_name,
    receipt_day;
