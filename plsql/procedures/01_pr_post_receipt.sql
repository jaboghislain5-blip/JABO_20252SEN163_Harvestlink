
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: PR_POST_RECEIPT
-- Purpose: Post a draft produce receipt into inventory.
-- ============================================================

CREATE OR REPLACE PROCEDURE pr_post_receipt (
    p_receipt_id IN produce_receipt.receipt_id%TYPE,
    p_location_id IN storage_location.location_id%TYPE,
    p_user_id IN system_user.user_id%TYPE,
    p_movement_count OUT NUMBER,
    p_total_quantity OUT NUMBER
)
IS
    v_cooperative_id produce_receipt.cooperative_id%TYPE;
    v_location_cooperative_id storage_location.cooperative_id%TYPE;
    v_user_cooperative_id system_user.cooperative_id%TYPE;
    v_user_active system_user.is_active%TYPE;

    e_receipt_not_ready EXCEPTION;
    e_invalid_location EXCEPTION;
    e_invalid_user EXCEPTION;
    e_wrong_cooperative EXCEPTION;
    e_inactive_user EXCEPTION;

BEGIN
    -- Initialize output parameters.
    p_movement_count := 0;
    p_total_quantity := 0;

    SAVEPOINT sp_post_receipt;

    -- 1. Validate required inputs.
    IF p_receipt_id IS NULL
       OR p_location_id IS NULL
       OR p_user_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20101,
            'Receipt, location and user IDs are required.'
        );
    END IF;

    -- 2. Retrieve and lock the receipt.
    SELECT cooperative_id
    INTO v_cooperative_id
    FROM produce_receipt
    WHERE receipt_id = p_receipt_id
    FOR UPDATE;

    -- 3. Check whether the receipt is ready.
    IF fn_can_post_receipt(p_receipt_id) <> 'Y' THEN
        RAISE e_receipt_not_ready;
    END IF;

    -- 4. Check storage location.
    BEGIN
        SELECT cooperative_id
        INTO v_location_cooperative_id
        FROM storage_location
        WHERE location_id = p_location_id;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_invalid_location;
    END;

    -- 5. Check posting user.
    BEGIN
        SELECT cooperative_id, is_active
        INTO v_user_cooperative_id, v_user_active
        FROM system_user
        WHERE user_id = p_user_id;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_invalid_user;
    END;

    -- 6. Ensure all records belong to the same cooperative.
    IF v_cooperative_id <> v_location_cooperative_id
       OR v_cooperative_id <> v_user_cooperative_id THEN
        RAISE e_wrong_cooperative;
    END IF;

    -- 7. Ensure the user is active.
    IF v_user_active <> 'Y' THEN
        RAISE e_inactive_user;
    END IF;

    -- 8. Calculate the receipt total.
    p_total_quantity := fn_get_receipt_total(p_receipt_id);

    -- 9. Create inbound stock movements.
    INSERT INTO stock_movement (
        coop_crop_id,
        from_location_id,
        to_location_id,
        movement_type,
        quantity,
        unit_of_measure,
        moved_at,
        recorded_by_user_id,
        receipt_detail_id,
        reference_note
    )
    SELECT
        rd.coop_crop_id,
        NULL,
        p_location_id,
        'RECEIPT',
        rd.accepted_quantity,
        rd.unit_of_measure,
        SYSTIMESTAMP,
        p_user_id,
        rd.receipt_detail_id,
        'HarvestLink - Posted produce receipt'
    FROM receipt_detail rd
    WHERE rd.receipt_id = p_receipt_id;

    p_movement_count := SQL%ROWCOUNT;

    -- 10. Update receipt status.
    UPDATE produce_receipt
    SET receipt_status = 'POSTED'
    WHERE receipt_id = p_receipt_id;

EXCEPTION
    WHEN e_receipt_not_ready THEN
        ROLLBACK TO sp_post_receipt;
        p_movement_count := 0;
        p_total_quantity := 0;
        RAISE_APPLICATION_ERROR(
            -20102,
            'Receipt cannot be posted. Check its status and detail lines.'
        );

    WHEN e_invalid_location THEN
        ROLLBACK TO sp_post_receipt;
        p_movement_count := 0;
        p_total_quantity := 0;
        RAISE_APPLICATION_ERROR(
            -20103,
            'Storage location does not exist.'
        );

    WHEN e_invalid_user THEN
        ROLLBACK TO sp_post_receipt;
        p_movement_count := 0;
        p_total_quantity := 0;
        RAISE_APPLICATION_ERROR(
            -20104,
            'Posting user does not exist.'
        );

    WHEN e_wrong_cooperative THEN
        ROLLBACK TO sp_post_receipt;
        p_movement_count := 0;
        p_total_quantity := 0;
        RAISE_APPLICATION_ERROR(
            -20105,
            'Receipt, location and user must belong to the same cooperative.'
        );

    WHEN e_inactive_user THEN
        ROLLBACK TO sp_post_receipt;
        p_movement_count := 0;
        p_total_quantity := 0;
        RAISE_APPLICATION_ERROR(
            -20106,
            'Inactive users cannot post receipts.'
        );

    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_post_receipt;
        p_movement_count := 0;
        p_total_quantity := 0;
        RAISE_APPLICATION_ERROR(
            -20107,
            'Receipt does not exist.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO sp_post_receipt;
        p_movement_count := 0;
        p_total_quantity := 0;
        RAISE_APPLICATION_ERROR(
            -20109,
            'PR_POST_RECEIPT failed: ' || SQLERRM
        );
END pr_post_receipt;
/

SHOW ERRORS PROCEDURE pr_post_receipt;
