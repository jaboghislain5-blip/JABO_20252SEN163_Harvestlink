SELECT
    c.cooperative_name,
    'KG' AS unit_of_measure,
    fn_coop_loss_total(
        c.cooperative_id,
        'KG',
        TIMESTAMP '2026-12-07 00:00:00',
        TIMESTAMP '2026-12-08 00:00:00'
    ) AS total_confirmed_loss
FROM cooperative c
WHERE c.cooperative_code = 'SYNTH-COOP-001';