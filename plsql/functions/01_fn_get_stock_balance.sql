
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: FN_GET_STOCK_BALANCE
-- Purpose: Calculate crop stock at a storage location.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_get_stock_balance (
    p_coop_crop_id IN coop_crop.coop_crop_id%TYPE,
    p_location_id  IN storage_location.location_id%TYPE
)
RETURN NUMBER
IS
    v_crop_cooperative_id
        coop_crop.cooperative_id%TYPE;

    v_location_cooperative_id
        storage_location.cooperative_id%TYPE;

    v_balance NUMBER(14,3);

    -- User-defined exceptions
    e_crop_not_found EXCEPTION;
    e_location_not_found EXCEPTION;
    e_cooperative_mismatch EXCEPTION;

BEGIN
    -- 1. Check whether the crop exists.
    BEGIN
        SELECT cooperative_id
        INTO v_crop_cooperative_id
        FROM coop_crop
        WHERE coop_crop_id = p_coop_crop_id;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_crop_not_found;
    END;

    -- 2. Check whether the storage location exists.
    BEGIN
        SELECT cooperative_id
        INTO v_location_cooperative_id
        FROM storage_location
        WHERE location_id = p_location_id;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_location_not_found;
    END;

    -- 3. Ensure the crop and location belong
    --    to the same cooperative.
    IF v_crop_cooperative_id <> v_location_cooperative_id THEN
        RAISE e_cooperative_mismatch;
    END IF;

    -- 4. Calculate the available stock.
    SELECT NVL(
        SUM(
            CASE
                WHEN to_location_id = p_location_id
                    THEN quantity

                WHEN from_location_id = p_location_id
                    THEN -quantity

                ELSE 0
            END
        ), 0
    )
    INTO v_balance
    FROM stock_movement
    WHERE coop_crop_id = p_coop_crop_id
      AND (
            from_location_id = p_location_id
         OR to_location_id = p_location_id
      );

    RETURN v_balance;

EXCEPTION
    WHEN e_crop_not_found THEN
        RAISE_APPLICATION_ERROR(
            -20051,
            'Crop ID does not exist.'
        );

    WHEN e_location_not_found THEN
        RAISE_APPLICATION_ERROR(
            -20052,
            'Storage location does not exist.'
        );

    WHEN e_cooperative_mismatch THEN
        RAISE_APPLICATION_ERROR(
            -20053,
            'Crop and storage location belong to different cooperatives.'
        );

    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20059,
            'FN_GET_STOCK_BALANCE failed: ' || SQLERRM
        );
END fn_get_stock_balance;
/

SHOW ERRORS FUNCTION fn_get_stock_balance;
