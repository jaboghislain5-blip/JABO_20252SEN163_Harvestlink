
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: PR_CONFIRM_STOCK_LOSS
-- Purpose: Confirm an investigated post-harvest stock loss.
-- ============================================================

CREATE OR REPLACE PROCEDURE pr_confirm_stock_loss (
    p_reconciliation_id IN
        stock_reconciliation.reconciliation_id%TYPE,

    p_loss_quantity IN
        loss_record.loss_quantity%TYPE,

    p_loss_reason IN
        loss_record.loss_reason%TYPE,

    p_user_id IN
        system_user.user_id%TYPE,

    p_loss_id OUT
        loss_record.loss_id%TYPE,

    p_confirmed_status OUT
        stock_reconciliation.investigation_status%TYPE
)
IS
    v_book_quantity
        stock_reconciliation.book_quantity_snapshot%TYPE;

    v_counted_quantity
        count_detail.counted_quantity%TYPE;

    v_discrepancy_status
        stock_reconciliation.discrepancy_status%TYPE;

    v_investigation_status
        stock_reconciliation.investigation_status%TYPE;

    v_loss_confirmed
        stock_reconciliation.loss_confirmed%TYPE;

    v_cooperative_id
        physical_stock_count.cooperative_id%TYPE;

    v_user_cooperative_id
        system_user.cooperative_id%TYPE;

    v_user_active
        system_user.is_active%TYPE;

    v_unit_of_measure
        coop_crop.unit_of_measure%TYPE;

    v_shortage_quantity NUMBER(14,3);
    v_existing_loss_count NUMBER;

    -- User-defined exceptions
    e_invalid_input EXCEPTION;
    e_reconciliation_not_found EXCEPTION;
    e_no_discrepancy EXCEPTION;
    e_investigation_incomplete EXCEPTION;
    e_loss_already_confirmed EXCEPTION;
    e_no_physical_loss EXCEPTION;
    e_invalid_loss_quantity EXCEPTION;
    e_reason_required EXCEPTION;
    e_user_not_found EXCEPTION;
    e_wrong_cooperative EXCEPTION;
    e_inactive_user EXCEPTION;

BEGIN
    -- Initialize OUT parameters.
    p_loss_id := NULL;
    p_confirmed_status := NULL;

    -- Establish transaction savepoint.
    SAVEPOINT sp_confirm_stock_loss;

    -- ========================================================
    -- STEP 1: VALIDATE INPUT PARAMETERS
    -- ========================================================

    IF p_reconciliation_id IS NULL
       OR p_user_id IS NULL THEN

        RAISE e_invalid_input;
    END IF;

    IF p_loss_quantity IS NULL
       OR p_loss_quantity <= 0 THEN

        RAISE e_invalid_loss_quantity;
    END IF;

    IF p_loss_reason IS NULL
       OR TRIM(p_loss_reason) IS NULL THEN

        RAISE e_reason_required;
    END IF;


    -- ========================================================
    -- STEP 2: RETRIEVE AND LOCK RECONCILIATION RECORD
    -- ========================================================

    BEGIN
        SELECT
            sr.book_quantity_snapshot,
            cd.counted_quantity,
            sr.discrepancy_status,
            sr.investigation_status,
            sr.loss_confirmed,
            psc.cooperative_id,
            cc.unit_of_measure

        INTO
            v_book_quantity,
            v_counted_quantity,
            v_discrepancy_status,
            v_investigation_status,
            v_loss_confirmed,
            v_cooperative_id,
            v_unit_of_measure

        FROM stock_reconciliation sr

        JOIN count_detail cd
            ON sr.count_detail_id = cd.count_detail_id

        JOIN physical_stock_count psc
            ON cd.count_id = psc.count_id

        JOIN coop_crop cc
            ON cd.coop_crop_id = cc.coop_crop_id

        WHERE sr.reconciliation_id = p_reconciliation_id

        FOR UPDATE OF sr.loss_confirmed;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_reconciliation_not_found;
    END;


    -- ========================================================
    -- STEP 3: VERIFY THAT A DISCREPANCY EXISTS
    -- ========================================================

    IF v_discrepancy_status <> 'DISCREPANCY_FOUND' THEN
        RAISE e_no_discrepancy;
    END IF;


   
    -- ========================================================
    -- STEP 4: CHECK WHETHER LOSS WAS ALREADY CONFIRMED
    -- Check this BEFORE investigation status.
    -- ========================================================

    SELECT COUNT(*)
    INTO v_existing_loss_count
    FROM loss_record
    WHERE reconciliation_id = p_reconciliation_id;

    IF v_loss_confirmed = 'Y'
       OR v_existing_loss_count > 0 THEN

        RAISE e_loss_already_confirmed;
    END IF;


    -- ========================================================
    -- STEP 5: VERIFY INVESTIGATION IS COMPLETED
    -- ========================================================

    IF v_investigation_status <> 'INVESTIGATED' THEN
        RAISE e_investigation_incomplete;
    END IF;


    -- ========================================================
    -- STEP 6: VERIFY AN ACTUAL PHYSICAL SHORTAGE
    -- ========================================================

    IF v_book_quantity <= v_counted_quantity THEN
        RAISE e_no_physical_loss;
    END IF;

    v_shortage_quantity :=
        v_book_quantity - v_counted_quantity;

    IF p_loss_quantity > v_shortage_quantity THEN
        RAISE e_invalid_loss_quantity;
    END IF;


    -- ========================================================
    -- STEP 7: VALIDATE CONFIRMING USER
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


    IF v_user_cooperative_id <> v_cooperative_id THEN
        RAISE e_wrong_cooperative;
    END IF;

    IF v_user_active <> 'Y' THEN
        RAISE e_inactive_user;
    END IF;


    -- ========================================================
    -- STEP 8: CREATE CONFIRMED LOSS RECORD
    -- ========================================================

    INSERT INTO loss_record (
        reconciliation_id,
        loss_quantity,
        unit_of_measure,
        loss_reason,
        confirmed_at,
        confirmed_by_user_id,
        notes
    )
    VALUES (
        p_reconciliation_id,
        p_loss_quantity,
        v_unit_of_measure,
        TRIM(p_loss_reason),
        SYSTIMESTAMP,
        p_user_id,
        'Confirmed through HarvestLink PL/SQL procedure.'
    )
    RETURNING loss_id INTO p_loss_id;


    -- ========================================================
    -- STEP 9: UPDATE RECONCILIATION STATUS
    -- ========================================================

    UPDATE stock_reconciliation
    SET
        loss_confirmed = 'Y',
        investigation_status = 'CLOSED',
        reviewed_by_user_id = p_user_id,
        reviewed_at = SYSTIMESTAMP
    WHERE reconciliation_id = p_reconciliation_id;


    -- ========================================================
    -- STEP 10: RECORD THE ACTION IN AUDIT_LOG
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
        'APPROVE',
        'LOSS_RECORD',
        TO_CHAR(p_loss_id),
        SYSTIMESTAMP,
        'Loss not yet confirmed.',
        'Confirmed loss: '
            || TO_CHAR(p_loss_quantity)
            || ' '
            || v_unit_of_measure
    );


    -- ========================================================
    -- STEP 11: RETURN RESULTS
    -- ========================================================

    p_confirmed_status := 'CLOSED';


EXCEPTION

    WHEN e_invalid_input THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20501,
            'Reconciliation ID and user ID are required.'
        );

    WHEN e_reconciliation_not_found THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20502,
            'Stock reconciliation record does not exist.'
        );

    WHEN e_no_discrepancy THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20503,
            'No stock discrepancy was recorded.'
        );

    WHEN e_investigation_incomplete THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20504,
            'The reconciliation must be INVESTIGATED before confirming a loss.'
        );

    WHEN e_loss_already_confirmed THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20505,
            'A loss has already been confirmed for this reconciliation.'
        );

    WHEN e_no_physical_loss THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20506,
            'Physical quantity is not below book quantity. No shortage exists.'
        );

    WHEN e_invalid_loss_quantity THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20507,
            'Loss quantity must be positive and cannot exceed the stock shortage.'
        );

    WHEN e_reason_required THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20508,
            'A loss reason must be provided.'
        );

    WHEN e_user_not_found THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20509,
            'Confirming user does not exist.'
        );

    WHEN e_wrong_cooperative THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20510,
            'User and reconciliation must belong to the same cooperative.'
        );

    WHEN e_inactive_user THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20511,
            'Inactive users cannot confirm losses.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO sp_confirm_stock_loss;
        p_loss_id := NULL;
        p_confirmed_status := NULL;

        RAISE_APPLICATION_ERROR(
            -20519,
            'PR_CONFIRM_STOCK_LOSS failed: ' || SQLERRM
        );

END pr_confirm_stock_loss;
/

SHOW ERRORS PROCEDURE pr_confirm_stock_loss;
