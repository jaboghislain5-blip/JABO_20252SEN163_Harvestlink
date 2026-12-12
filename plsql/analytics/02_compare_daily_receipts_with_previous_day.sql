
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Analytics: COMPARE DAILY RECEIPTS USING LAG()
-- Business Question:
-- Is the quantity received increasing or decreasing
-- compared with the previous recorded receipt day?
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
),

receipt_comparison AS (
    SELECT
        receipt_day,
        cooperative_id,
        cooperative_name,
        coop_crop_id,
        crop_name,
        total_quantity_received,

        LAG(total_quantity_received) OVER (
            PARTITION BY cooperative_id, coop_crop_id
            ORDER BY receipt_day
        ) AS previous_day_quantity

    FROM daily_receipts
)

SELECT
    cooperative_name,
    crop_name,
    receipt_day,
    total_quantity_received,
    previous_day_quantity,

    CASE
        WHEN previous_day_quantity IS NULL
            THEN 'FIRST RECORDED DAY'
        WHEN total_quantity_received > previous_day_quantity
            THEN 'INCREASED'
        WHEN total_quantity_received < previous_day_quantity
            THEN 'DECREASED'
        ELSE 'UNCHANGED'
    END AS receipt_trend,

    CASE
        WHEN previous_day_quantity IS NOT NULL
        THEN total_quantity_received - previous_day_quantity
    END AS quantity_difference

FROM receipt_comparison

ORDER BY
    cooperative_name,
    crop_name,
    receipt_day;
