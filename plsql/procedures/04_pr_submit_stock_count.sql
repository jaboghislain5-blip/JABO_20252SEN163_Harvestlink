
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: PR_SUBMIT_STOCK_COUNT
-- Purpose: Submit a completed physical stock count.
-- ============================================================

CREATE OR REPLACE PROCEDURE pr_submit_stock_count (
    p_count_id IN physical_stock_count.count_id%TYPE,
    p_user_id IN system_user.user_id%TYPE,
    p_detail_count OUT NUMBER,
    p_new_status OUT physical_stock_count.count_status%TYPE
)
IS
    v_cooperative_id physical_stock_count.cooperative_id%TYPE;
    v_count_status physical_stock_count.count_status%TYPE;

    v_user_cooperative_id system_user.cooperative_id%TYPE;
    v_user_active system_user.is_active%TYPE;

    v_detail_count NUMBER;

    -- User-defined exceptions
    e_invalid_input EXCEPTION;
    e_count_not_found EXCEPTION;
    e_count_not_open EXCEPTION;
    e_no_details EXCEPTION;
    e_user_not_found EXCEPTION;
    e_wrong_cooperative EXCEPTION;
    e_inactive_user EXCEPTION;

BEGIN
    -- Initialize OUT parameters.
    p_detail_count := 0;
    p_new_status := NULL;

    SAVEPOINT sp_submit_stock_count;

    -- ========================================================
    -- STEP 1: VALIDATE INPUT PARAMETERS
    -- ========================================================

    IF p_count_id IS NULL OR p_user_id IS NULL THEN
        RAISE e_invalid_input;
    END IF;


    -- ========================================================
    -- STEP 2: RETRIEVE AND LOCK THE STOCK COUNT
    -- ========================================================

    BEGIN
        SELECT cooperative_id, count_status
        INTO v_cooperative_id, v_count_status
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
    -- STEP 3: VERIFY COUNT DETAILS EXIST
    -- ========================================================

    SELECT COUNT(*)
    INTO v_detail_count
    FROM count_detail
    WHERE count_id = p_count_id;

    IF v_detail_count = 0 THEN
        RAISE e_no_details;
    END IF;


    -- ========================================================
    -- STEP 4: VALIDATE SUBMITTING USER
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

    IF v_cooperative_id <> v_user_cooperative_id THEN
        RAISE e_wrong_cooperative;
    END IF;

    IF v_user_active <> 'Y' THEN
        RAISE e_inactive_user;
    END IF;


    -- ========================================================
    -- STEP 5: SUBMIT THE STOCK COUNT
    -- ========================================================

    UPDATE physical_stock_count
    SET count_status = 'SUBMITTED'
    WHERE count_id = p_count_id
      AND count_status = 'OPEN';

    IF SQL%ROWCOUNT <> 1 THEN
        RAISE e_count_not_open;
    END IF;


    -- ========================================================
    -- STEP 6: RECORD THE ACTION IN AUDIT_LOG
    -- ========================================================

    INSERT INTO audit_log (
        user_id,
        event_type,
        entity_name,
        record_key,
        event_at,
        old_value_summary,
        new_value_summary
    )
    VALUES (
        p_user_id,
        'UPDATE',
        'PHYSICAL_STOCK_COUNT',
        TO_CHAR(p_count_id),
        SYSTIMESTAMP,
        'Count status: OPEN',
        'Count status: SUBMITTED; Detail lines: '
            || TO_CHAR(v_detail_count)
    );


    -- ========================================================
    -- STEP 7: RETURN RESULTS
    -- ========================================================

    p_detail_count := v_detail_count;
    p_new_status := 'SUBMITTED';


EXCEPTION

    WHEN e_invalid_input THEN
        ROLLBACK TO sp_submit_stock_count;
        p_detail_count := 0;
        p_new_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20401,
            'Stock count ID and user ID are required.'
        );

    WHEN e_count_not_found THEN
        ROLLBACK TO sp_submit_stock_count;
        p_detail_count := 0;
        p_new_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20402,
            'Physical stock count does not exist.'
        );

    WHEN e_count_not_open THEN
        ROLLBACK TO sp_submit_stock_count;
        p_detail_count := 0;
        p_new_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20403,
            'Only OPEN stock counts can be submitted.'
        );

    WHEN e_no_details THEN
        ROLLBACK TO sp_submit_stock_count;
        p_detail_count := 0;
        p_new_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20404,
            'Cannot submit a stock count without count details.'
        );

    WHEN e_user_not_found THEN
        ROLLBACK TO sp_submit_stock_count;
        p_detail_count := 0;
        p_new_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20405,
            'Submitting user does not exist.'
        );

    WHEN e_wrong_cooperative THEN
        ROLLBACK TO sp_submit_stock_count;
        p_detail_count := 0;
        p_new_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20406,
            'User and stock count must belong to the same cooperative.'
        );

    WHEN e_inactive_user THEN
        ROLLBACK TO sp_submit_stock_count;
        p_detail_count := 0;
        p_new_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20407,
            'Inactive users cannot submit stock counts.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO sp_submit_stock_count;
        p_detail_count := 0;
        p_new_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20409,
            'PR_SUBMIT_STOCK_COUNT failed: ' || SQLERRM
        );

END pr_submit_stock_count;
/

SHOW ERRORS PROCEDURE pr_submit_stock_count;
