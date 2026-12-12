SELECT
    receipt_number,
    fn_get_receipt_total(receipt_id) AS total_quantity
FROM produce_receipt
WHERE receipt_number = 'SYN-REC-001';