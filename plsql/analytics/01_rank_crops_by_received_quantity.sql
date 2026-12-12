
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Analytics: RANK CROPS BY RECEIVED QUANTITY
-- Business Question:
-- Which crops contribute the highest received quantities?
-- ============================================================

WITH crop_receipt_totals AS (
    SELECT
        c.cooperative_id,
        c.cooperative_name,
        cc.coop_crop_id,
        cc.crop_name,
        rd.unit_of_measure,

        SUM(rd.accepted_quantity) AS total_quantity_received

    FROM produce_receipt pr

    JOIN cooperative c
        ON pr.cooperative_id = c.cooperative_id

    JOIN receipt_detail rd
        ON pr.receipt_id = rd.receipt_id

    JOIN coop_crop cc
        ON rd.coop_crop_id = cc.coop_crop_id

    WHERE pr.receipt_status = 'POSTED'

    GROUP BY
        c.cooperative_id,
        c.cooperative_name,
        cc.coop_crop_id,
        cc.crop_name,
        rd.unit_of_measure
)

SELECT
    cooperative_name,
    crop_name,
    unit_of_measure,
    total_quantity_received,

    RANK() OVER (
        PARTITION BY cooperative_id
        ORDER BY total_quantity_received DESC
    ) AS crop_rank

FROM crop_receipt_totals

ORDER BY
    cooperative_name,
    crop_rank,
    crop_name;
