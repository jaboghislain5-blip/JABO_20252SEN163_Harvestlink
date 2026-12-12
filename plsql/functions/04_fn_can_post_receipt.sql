
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: FN_CAN_POST_RECEIPT
-- Purpose: Check whether a receipt is ready for posting.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_can_post_receipt (
    p_receipt_id IN produce_receipt.receipt_id%TYPE
)
RETURN VARCHAR2
IS
    v_receipt_status produce_receipt.receipt_status%TYPE;
    v_line_count NUMBER;

    e_receipt_not_found EXCEPTION;

BEGIN
    -- 1. Retrieve the receipt status.
    BEGIN
        SELECT receipt_status
        INTO v_receipt_status
        FROM produce_receipt
        WHERE receipt_id = p_receipt_id;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_receipt_not_found;
    END;

    -- 2. Count the receipt detail lines.
    SELECT COUNT(*)
    INTO v_line_count
    FROM receipt_detail
    WHERE receipt_id = p_receipt_id;

    -- 3. Check whether the receipt can be posted.
    IF v_receipt_status = 'DRAFT'
       AND v_line_count > 0 THEN

        RETURN 'Y';

    ELSE
        RETURN 'N';
    END IF;

EXCEPTION
    WHEN e_receipt_not_found THEN
        RAISE_APPLICATION_ERROR(
            -20081,
            'Receipt ID does not exist.'
        );

    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20089,
            'FN_CAN_POST_RECEIPT failed: ' || SQLERRM
        );
END fn_can_post_receipt;
/

SHOW ERRORS FUNCTION fn_can_post_receipt;
