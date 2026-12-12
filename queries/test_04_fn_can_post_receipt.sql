SELECT
    receipt_number,
    receipt_status,
    fn_can_post_receipt(receipt_id) AS can_be_posted
FROM produce_receipt
WHERE receipt_number = 'SYN-REC-001';