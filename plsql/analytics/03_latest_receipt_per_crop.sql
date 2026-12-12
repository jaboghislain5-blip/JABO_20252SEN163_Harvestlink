
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Analytics: LATEST RECEIPT PER CROP
-- Business Question:
-- What is the most recent receipt and quantity received
-- for each crop in every cooperative?
-- ============================================================

WITH receipt_crop_totals AS (
    SELECT
        c.cooperative_id,
        c.cooperative_name,
        cc.coop_crop_id,
        cc.crop_name,
        rd.unit_of_measure,
        pr.receipt_id,
        pr.receipt_number,
        pr.received_at,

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
        rd.unit_of_measure,
        pr.receipt_id,
        pr.receipt_number,
        pr.received_at
),

ranked_receipts AS (
    SELECT
        receipt_crop_totals.*,

        ROW_NUMBER() OVER (
            PARTITION BY cooperative_id, coop_crop_id
            ORDER BY received_at DESC, receipt_id DESC
        ) AS receipt_row_number

    FROM receipt_crop_totals
)

SELECT
    cooperative_name,
    crop_name,
    receipt_number,
    received_at,
    total_quantity_received,
    unit_of_measure

FROM ranked_receipts

WHERE receipt_row_number = 1

ORDER BY cooperative_name, crop_name;
