--Test the function with real database records
SELECT
    cc.crop_name,
    sl.location_name,
    cc.unit_of_measure,
    fn_get_stock_balance(
        cc.coop_crop_id,
        sl.location_id
    ) AS available_stock
FROM coop_crop cc
JOIN cooperative c
    ON c.cooperative_id = cc.cooperative_id
JOIN storage_location sl
    ON sl.cooperative_id = c.cooperative_id
WHERE c.cooperative_code = 'SYNTH-COOP-001'
  AND cc.crop_name = 'SYNTHETIC Maize'
  AND sl.location_code = 'SYN-L-001';
