
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: FN_GET_RECEIPT_TOTAL
-- Purpose: Calculate total accepted quantity for a receipt.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_get_receipt_total (
    p_receipt_id IN produce_receipt.receipt_id%TYPE
)
RETURN NUMBER
IS
    v_receipt_number produce_receipt.receipt_number%TYPE;
    v_total_quantity NUMBER(14,3);

    e_receipt_not_found EXCEPTION;

BEGIN
    -- 1. Confirm that the receipt exists.
    BEGIN
        SELECT receipt_number
        INTO v_receipt_number
        FROM produce_receipt
        WHERE receipt_id = p_receipt_id;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_receipt_not_found;
    END;

    -- 2. Calculate total accepted quantity.
    SELECT NVL(SUM(accepted_quantity), 0)
    INTO v_total_quantity
    FROM receipt_detail
    WHERE receipt_id = p_receipt_id;

    RETURN v_total_quantity;

EXCEPTION
    WHEN e_receipt_not_found THEN
        RAISE_APPLICATION_ERROR(
            -20061,
            'Receipt ID does not exist.'
        );

    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20069,
            'FN_GET_RECEIPT_TOTAL failed: ' || SQLERRM
        );
END fn_get_receipt_total;
/

SHOW ERRORS FUNCTION fn_get_receipt_total;
