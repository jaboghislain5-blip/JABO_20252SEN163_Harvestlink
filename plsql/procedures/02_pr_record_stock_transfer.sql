
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: PR_RECORD_STOCK_TRANSFER
-- Purpose: Transfer produce between storage locations.
-- ============================================================

CREATE OR REPLACE PROCEDURE pr_record_stock_transfer (
    p_coop_crop_id IN coop_crop.coop_crop_id%TYPE,
    p_from_location_id IN storage_location.location_id%TYPE,
    p_to_location_id IN storage_location.location_id%TYPE,
    p_quantity IN stock_movement.quantity%TYPE,
    p_user_id IN system_user.user_id%TYPE,
    p_movement_id OUT stock_movement.movement_id%TYPE,
    p_source_balance_after OUT NUMBER,
    p_destination_balance_after OUT NUMBER
)
IS
    v_crop_cooperative_id coop_crop.cooperative_id%TYPE;
    v_from_cooperative_id storage_location.cooperative_id%TYPE;
    v_to_cooperative_id storage_location.cooperative_id%TYPE;
    v_user_cooperative_id system_user.cooperative_id%TYPE;

    v_user_active system_user.is_active%TYPE;
    v_unit_of_measure coop_crop.unit_of_measure%TYPE;

    v_source_balance NUMBER(14,3);

    -- User-defined exceptions
    e_crop_not_found EXCEPTION;
    e_source_location_not_found EXCEPTION;
    e_destination_location_not_found EXCEPTION;
    e_user_not_found EXCEPTION;
    e_invalid_quantity EXCEPTION;
    e_same_location EXCEPTION;
    e_wrong_cooperative EXCEPTION;
    e_inactive_user EXCEPTION;
    e_insufficient_stock EXCEPTION;

BEGIN
    -- Initialize OUT parameters.
    p_movement_id := NULL;
    p_source_balance_after := 0;
    p_destination_balance_after := 0;

    -- Establish a transaction savepoint.
    SAVEPOINT sp_stock_transfer;

    -- ========================================================
    -- STEP 1: VALIDATE INPUT PARAMETERS
    -- ========================================================

    IF p_coop_crop_id IS NULL
       OR p_from_location_id IS NULL
       OR p_to_location_id IS NULL
       OR p_user_id IS NULL THEN

        RAISE_APPLICATION_ERROR(
            -20201,
            'Crop, locations and user IDs are required.'
        );
    END IF;

    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE e_invalid_quantity;
    END IF;

    IF p_from_location_id = p_to_location_id THEN
        RAISE e_same_location;
    END IF;


    -- ========================================================
    -- STEP 2: RETRIEVE CROP DETAILS
    -- ========================================================

    BEGIN
        SELECT cooperative_id, unit_of_measure
        INTO v_crop_cooperative_id, v_unit_of_measure
        FROM coop_crop
        WHERE coop_crop_id = p_coop_crop_id
          AND is_active = 'Y';

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_crop_not_found;
    END;


    -- ========================================================
    -- STEP 3: RETRIEVE SOURCE LOCATION
    -- ========================================================

    BEGIN
        SELECT cooperative_id
        INTO v_from_cooperative_id
        FROM storage_location
        WHERE location_id = p_from_location_id
          AND is_active = 'Y';

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_source_location_not_found;
    END;


    -- ========================================================
    -- STEP 4: RETRIEVE DESTINATION LOCATION
    -- ========================================================

    BEGIN
        SELECT cooperative_id
        INTO v_to_cooperative_id
        FROM storage_location
        WHERE location_id = p_to_location_id
          AND is_active = 'Y';

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_destination_location_not_found;
    END;


    -- ========================================================
    -- STEP 5: RETRIEVE USER DETAILS
    -- ========================================================

    BEGIN
        SELECT cooperative_id, is_active
        INTO v_user_cooperative_id, v_user_active
        FROM system_user
        WHERE user_id = p_user_id;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_user_not_found;
    END;


    -- ========================================================
    -- STEP 6: CHECK COOPERATIVE OWNERSHIP
    -- ========================================================

    IF v_crop_cooperative_id <> v_from_cooperative_id
       OR v_crop_cooperative_id <> v_to_cooperative_id
       OR v_crop_cooperative_id <> v_user_cooperative_id THEN

        RAISE e_wrong_cooperative;
    END IF;


    -- ========================================================
    -- STEP 7: CHECK USER STATUS
    -- ========================================================

    IF v_user_active <> 'Y' THEN
        RAISE e_inactive_user;
    END IF;


    -- ========================================================
    -- STEP 8: CHECK AVAILABLE SOURCE STOCK
    -- ========================================================

    v_source_balance := fn_get_stock_balance(
        p_coop_crop_id,
        p_from_location_id
    );

    IF v_source_balance < p_quantity THEN
        RAISE e_insufficient_stock;
    END IF;


    -- ========================================================
    -- STEP 9: INSERT STOCK TRANSFER MOVEMENT
    -- Corrected to use INSERT VALUES with RETURNING INTO.
    -- ========================================================

    INSERT INTO stock_movement (
        coop_crop_id,
        from_location_id,
        to_location_id,
        movement_type,
        quantity,
        unit_of_measure,
        moved_at,
        recorded_by_user_id,
        reference_note
    )
    VALUES (
        p_coop_crop_id,
        p_from_location_id,
        p_to_location_id,
        'TRANSFER',
        p_quantity,
        v_unit_of_measure,
        SYSTIMESTAMP,
        p_user_id,
        'HarvestLink - Recorded stock transfer'
    )
    RETURNING movement_id INTO p_movement_id;


    -- ========================================================
    -- STEP 10: CALCULATE UPDATED STOCK BALANCES
    -- ========================================================

    p_source_balance_after := fn_get_stock_balance(
        p_coop_crop_id,
        p_from_location_id
    );

    p_destination_balance_after := fn_get_stock_balance(
        p_coop_crop_id,
        p_to_location_id
    );


EXCEPTION

    WHEN e_crop_not_found THEN
        ROLLBACK TO sp_stock_transfer;
        p_movement_id := NULL;
        p_source_balance_after := 0;
        p_destination_balance_after := 0;

        RAISE_APPLICATION_ERROR(
            -20202,
            'Crop does not exist or is inactive.'
        );


    WHEN e_source_location_not_found THEN
        ROLLBACK TO sp_stock_transfer;
        p_movement_id := NULL;
        p_source_balance_after := 0;
        p_destination_balance_after := 0;

        RAISE_APPLICATION_ERROR(
            -20203,
            'Source location does not exist or is inactive.'
        );


    WHEN e_destination_location_not_found THEN
        ROLLBACK TO sp_stock_transfer;
        p_movement_id := NULL;
        p_source_balance_after := 0;
        p_destination_balance_after := 0;

        RAISE_APPLICATION_ERROR(
            -20204,
            'Destination location does not exist or is inactive.'
        );


    WHEN e_user_not_found THEN
        ROLLBACK TO sp_stock_transfer;
        p_movement_id := NULL;
        p_source_balance_after := 0;
        p_destination_balance_after := 0;

        RAISE_APPLICATION_ERROR(
            -20205,
            'User does not exist.'
        );


    WHEN e_invalid_quantity THEN
        ROLLBACK TO sp_stock_transfer;
        p_movement_id := NULL;
        p_source_balance_after := 0;
        p_destination_balance_after := 0;

        RAISE_APPLICATION_ERROR(
            -20206,
            'Transfer quantity must be greater than zero.'
        );


    WHEN e_same_location THEN
        ROLLBACK TO sp_stock_transfer;
        p_movement_id := NULL;
        p_source_balance_after := 0;
        p_destination_balance_after := 0;

        RAISE_APPLICATION_ERROR(
            -20207,
            'Source and destination must be different.'
        );


    WHEN e_wrong_cooperative THEN
        ROLLBACK TO sp_stock_transfer;
        p_movement_id := NULL;
        p_source_balance_after := 0;
        p_destination_balance_after := 0;

        RAISE_APPLICATION_ERROR(
            -20208,
            'All records must belong to the same cooperative.'
        );


    WHEN e_inactive_user THEN
        ROLLBACK TO sp_stock_transfer;
        p_movement_id := NULL;
        p_source_balance_after := 0;
        p_destination_balance_after := 0;

        RAISE_APPLICATION_ERROR(
            -20209,
            'Inactive users cannot transfer stock.'
        );


    WHEN e_insufficient_stock THEN
        ROLLBACK TO sp_stock_transfer;
        p_movement_id := NULL;
        p_source_balance_after := 0;
        p_destination_balance_after := 0;

        RAISE_APPLICATION_ERROR(
            -20210,
            'Insufficient stock for this transfer.'
        );


    WHEN OTHERS THEN
        ROLLBACK TO sp_stock_transfer;
        p_movement_id := NULL;
        p_source_balance_after := 0;
        p_destination_balance_after := 0;

        RAISE_APPLICATION_ERROR(
            -20219,
            'PR_RECORD_STOCK_TRANSFER failed: ' || SQLERRM
        );

END pr_record_stock_transfer;
/

SHOW ERRORS PROCEDURE pr_record_stock_transfer;
