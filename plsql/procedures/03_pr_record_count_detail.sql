
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: PR_RECORD_COUNT_DETAIL
-- Purpose: Record physical stock quantities during inventory.
-- ============================================================

CREATE OR REPLACE PROCEDURE pr_record_count_detail (
    p_count_id IN physical_stock_count.count_id%TYPE,
    p_location_id IN storage_location.location_id%TYPE,
    p_coop_crop_id IN coop_crop.coop_crop_id%TYPE,
    p_counted_quantity IN OUT count_detail.counted_quantity%TYPE,
    p_count_detail_id OUT count_detail.count_detail_id%TYPE
)
IS
    v_count_cooperative_id
        physical_stock_count.cooperative_id%TYPE;

    v_count_status
        physical_stock_count.count_status%TYPE;

    v_location_cooperative_id
        storage_location.cooperative_id%TYPE;

    v_crop_cooperative_id
        coop_crop.cooperative_id%TYPE;

    v_unit_of_measure
        coop_crop.unit_of_measure%TYPE;

    -- User-defined exceptions
    e_count_not_open EXCEPTION;
    e_count_not_found EXCEPTION;
    e_location_not_found EXCEPTION;
    e_crop_not_found EXCEPTION;
    e_wrong_cooperative EXCEPTION;
    e_invalid_quantity EXCEPTION;

BEGIN
    -- Initialize the OUT parameter.
    p_count_detail_id := NULL;

    -- Establish a savepoint.
    SAVEPOINT sp_record_count_detail;

    -- ========================================================
    -- STEP 1: VALIDATE REQUIRED INPUTS
    -- ========================================================

    IF p_count_id IS NULL
       OR p_location_id IS NULL
       OR p_coop_crop_id IS NULL THEN

        RAISE_APPLICATION_ERROR(
            -20301,
            'Count, location and crop IDs are required.'
        );
    END IF;

    IF p_counted_quantity IS NULL
       OR p_counted_quantity < 0 THEN

        RAISE e_invalid_quantity;
    END IF;

    -- Accept a maximum of three decimal places.
    p_counted_quantity := ROUND(p_counted_quantity, 3);


    -- ========================================================
    -- STEP 2: RETRIEVE AND LOCK THE PHYSICAL STOCK COUNT
    -- ========================================================

    BEGIN
        SELECT cooperative_id, count_status
        INTO v_count_cooperative_id, v_count_status
        FROM physical_stock_count
        WHERE count_id = p_count_id
        FOR UPDATE;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_count_not_found;
    END;

    IF v_count_status <> 'OPEN' THEN
        RAISE e_count_not_open;
    END IF;


    -- ========================================================
    -- STEP 3: VALIDATE STORAGE LOCATION
    -- ========================================================

    BEGIN
        SELECT cooperative_id
        INTO v_location_cooperative_id
        FROM storage_location
        WHERE location_id = p_location_id
          AND is_active = 'Y';

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_location_not_found;
    END;


    -- ========================================================
    -- STEP 4: VALIDATE COOPERATIVE CROP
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
    -- STEP 5: CHECK COOPERATIVE OWNERSHIP
    -- ========================================================

    IF v_count_cooperative_id <> v_location_cooperative_id
       OR v_count_cooperative_id <> v_crop_cooperative_id THEN

        RAISE e_wrong_cooperative;
    END IF;


    -- ========================================================
    -- STEP 6: INSERT COUNT DETAIL
    -- ========================================================

    INSERT INTO count_detail (
        count_id,
        location_id,
        coop_crop_id,
        counted_quantity,
        unit_of_measure
    )
    VALUES (
        p_count_id,
        p_location_id,
        p_coop_crop_id,
        p_counted_quantity,
        v_unit_of_measure
    )
    RETURNING count_detail_id INTO p_count_detail_id;


EXCEPTION

    WHEN e_count_not_found THEN
        ROLLBACK TO sp_record_count_detail;
        p_count_detail_id := NULL;

        RAISE_APPLICATION_ERROR(
            -20302,
            'Physical stock count does not exist.'
        );

    WHEN e_count_not_open THEN
        ROLLBACK TO sp_record_count_detail;
        p_count_detail_id := NULL;

        RAISE_APPLICATION_ERROR(
            -20303,
            'Count details can only be recorded for OPEN stock counts.'
        );

    WHEN e_location_not_found THEN
        ROLLBACK TO sp_record_count_detail;
        p_count_detail_id := NULL;

        RAISE_APPLICATION_ERROR(
            -20304,
            'Storage location does not exist or is inactive.'
        );

    WHEN e_crop_not_found THEN
        ROLLBACK TO sp_record_count_detail;
        p_count_detail_id := NULL;

        RAISE_APPLICATION_ERROR(
            -20305,
            'Cooperative crop does not exist or is inactive.'
        );

    WHEN e_wrong_cooperative THEN
        ROLLBACK TO sp_record_count_detail;
        p_count_detail_id := NULL;

        RAISE_APPLICATION_ERROR(
            -20306,
            'Count, crop and storage location must belong to the same cooperative.'
        );

    WHEN e_invalid_quantity THEN
        ROLLBACK TO sp_record_count_detail;
        p_count_detail_id := NULL;

        RAISE_APPLICATION_ERROR(
            -20307,
            'Counted quantity must be zero or greater.'
        );

    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO sp_record_count_detail;
        p_count_detail_id := NULL;

        RAISE_APPLICATION_ERROR(
            -20308,
            'A count detail already exists for this crop and location.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO sp_record_count_detail;
        p_count_detail_id := NULL;

        RAISE_APPLICATION_ERROR(
            -20309,
            'PR_RECORD_COUNT_DETAIL failed: ' || SQLERRM
        );

END pr_record_count_detail;
/

SHOW ERRORS PROCEDURE pr_record_count_detail;
