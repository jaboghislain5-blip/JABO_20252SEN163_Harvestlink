
-- ============================================================
-- Script: 09_cascade_tests.sql
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda
-- Course: INSY 8311 - Database Development with PL/SQL
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- Purpose: Test CASCADE, SET NULL and NO ACTION.
-- ============================================================

SET SERVEROUTPUT ON SIZE UNLIMITED;

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

PROMPT ================================================
PROMPT HARVESTLINK RWANDA - REFERENTIAL ACTION TESTS
PROMPT ================================================

-- Savepoint ensures all temporary test records can be removed.
SAVEPOINT phase4_ref_action_tests;


DECLARE
    -- Existing NISR parent records
    v_segment_id NUMBER(10);
    v_farmer_local_id VARCHAR2(30);
    v_plot_no NUMBER(5);
    v_crop_id NUMBER(10);

    -- Temporary NISR test record
    v_observation_id NUMBER(10);
    v_explanation_count NUMBER;

    -- Temporary operational test records
    v_cooperative_id NUMBER(10);
    v_member_id NUMBER(10);
    v_user_id NUMBER(10);
    v_coop_crop_id NUMBER(10);
    v_location_id NUMBER(10);
    v_receipt_id NUMBER(10);
    v_receipt_detail_id NUMBER(10);
    v_movement_id NUMBER(10);

    -- Verification variables
    v_reference_value NUMBER(10);
    v_parent_count NUMBER(10);

    -- Unique test suffix
    v_suffix VARCHAR2(30);

BEGIN

    v_suffix := TO_CHAR(
        SYSTIMESTAMP,
        'YYYYMMDDHH24MISSFF3'
    );

    DBMS_OUTPUT.PUT_LINE('Starting referential action tests...');
    DBMS_OUTPUT.PUT_LINE(' ');


    -- ========================================================
    -- TEST 1: ON DELETE CASCADE
    -- Parent: PLOT_CROP_OBSERVATION
    -- Child:  PLOT_CROP_EXPLANATION
    -- ========================================================

    DBMS_OUTPUT.PUT_LINE('TEST 1: ON DELETE CASCADE');

    -- Obtain an existing plot key.
    SELECT
        segment_id,
        farmer_local_id,
        plot_no
    INTO
        v_segment_id,
        v_farmer_local_id,
        v_plot_no
    FROM plot
    WHERE ROWNUM = 1;

    -- Obtain an existing crop.
    SELECT MIN(crop_id)
    INTO v_crop_id
    FROM crop;

    IF v_crop_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20091,
            'No crop records found for the CASCADE test.'
        );
    END IF;

    -- Generate an unused observation ID.
    SELECT NVL(MAX(source_observation_id), 0) + 1
    INTO v_observation_id
    FROM plot_crop_observation;

    -- Create a temporary parent observation.
    INSERT INTO plot_crop_observation (
        source_observation_id,
        segment_id,
        farmer_local_id,
        plot_no,
        crop_id
    )
    VALUES (
        v_observation_id,
        v_segment_id,
        v_farmer_local_id,
        v_plot_no,
        v_crop_id
    );

    -- Create a dependent explanation.
    INSERT INTO plot_crop_explanation (
        source_observation_id,
        sequence_no,
        explanation_text
    )
    VALUES (
        v_observation_id,
        1,
        'TEMPORARY CASCADE TEST RECORD'
    );

    -- Delete the parent observation.
    DELETE FROM plot_crop_observation
    WHERE source_observation_id = v_observation_id;

    -- Check whether the child was automatically deleted.
    SELECT COUNT(*)
    INTO v_explanation_count
    FROM plot_crop_explanation
    WHERE source_observation_id = v_observation_id;

    IF v_explanation_count = 0 THEN

        DBMS_OUTPUT.PUT_LINE(
            'PASS 1: CASCADE automatically deleted the child explanation.'
        );

    ELSE

        RAISE_APPLICATION_ERROR(
            -20092,
            'CASCADE test failed: child explanation still exists.'
        );

    END IF;


    -- ========================================================
    -- CREATE TEMPORARY OPERATIONAL TEST RECORDS
    -- These are not NISR survey observations.
    -- ========================================================

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('Creating temporary operational test records...');


    -- Create a cooperative.
    INSERT INTO cooperative (
        cooperative_code,
        cooperative_name,
        status
    )
    VALUES (
        'P4R' || SUBSTR(v_suffix, -12),
        'PHASE IV TEST COOPERATIVE',
        'ACTIVE'
    )
    RETURNING cooperative_id INTO v_cooperative_id;


    -- Create a member.
    INSERT INTO cooperative_member (
        cooperative_id,
        member_code,
        member_name
    )
    VALUES (
        v_cooperative_id,
        'M' || SUBSTR(v_suffix, -12),
        'PHASE IV TEST MEMBER'
    )
    RETURNING member_id INTO v_member_id;


    -- Create a system user.
    INSERT INTO system_user (
        cooperative_id,
        username,
        display_name,
        role,
        is_active
    )
    VALUES (
        v_cooperative_id,
        'p4test_' || v_suffix,
        'PHASE IV TEST USER',
        'INVENTORY',
        'Y'
    )
    RETURNING user_id INTO v_user_id;


    -- Create a cooperative crop.
    INSERT INTO coop_crop (
        cooperative_id,
        crop_name,
        unit_of_measure
    )
    VALUES (
        v_cooperative_id,
        'PHASE IV TEST CROP',
        'KG'
    )
    RETURNING coop_crop_id INTO v_coop_crop_id;


    -- Create a storage location.
    INSERT INTO storage_location (
        cooperative_id,
        location_code,
        location_name,
        location_type
    )
    VALUES (
        v_cooperative_id,
        'L' || SUBSTR(v_suffix, -12),
        'PHASE IV TEST WAREHOUSE',
        'WAREHOUSE'
    )
    RETURNING location_id INTO v_location_id;


    -- Create a produce receipt.
    INSERT INTO produce_receipt (
        cooperative_id,
        member_id,
        receipt_number,
        received_at,
        received_by_user_id
    )
    VALUES (
        v_cooperative_id,
        v_member_id,
        'R' || SUBSTR(v_suffix, -12),
        SYSTIMESTAMP,
        v_user_id
    )
    RETURNING receipt_id INTO v_receipt_id;


    -- Create a receipt detail.
    INSERT INTO receipt_detail (
        receipt_id,
        coop_crop_id,
        accepted_quantity,
        unit_of_measure
    )
    VALUES (
        v_receipt_id,
        v_coop_crop_id,
        100,
        'KG'
    )
    RETURNING receipt_detail_id INTO v_receipt_detail_id;


    -- Create a stock movement linked to the receipt detail.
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
    VALUES (
        v_coop_crop_id,
        NULL,
        v_location_id,
        'RECEIPT',
        100,
        'KG',
        SYSTIMESTAMP,
        v_user_id,
        v_receipt_detail_id,
        'TEMPORARY SET NULL TEST RECORD'
    )
    RETURNING movement_id INTO v_movement_id;


    -- ========================================================
    -- TEST 2: ON DELETE SET NULL
    -- Parent: RECEIPT_DETAIL
    -- Child: STOCK_MOVEMENT
    -- ========================================================

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 2: ON DELETE SET NULL');

    -- Delete the receipt detail.
    DELETE FROM receipt_detail
    WHERE receipt_detail_id = v_receipt_detail_id;

    -- Verify that the stock movement still exists.
    SELECT COUNT(*)
    INTO v_parent_count
    FROM stock_movement
    WHERE movement_id = v_movement_id;

    -- Verify that its optional foreign key became NULL.
    SELECT COUNT(*)
    INTO v_reference_value
    FROM stock_movement
    WHERE movement_id = v_movement_id
      AND receipt_detail_id IS NULL;

    IF v_parent_count = 1 AND v_reference_value = 1 THEN

        DBMS_OUTPUT.PUT_LINE(
            'PASS 2: SET NULL preserved the stock movement and cleared its optional reference.'
        );

    ELSE

        RAISE_APPLICATION_ERROR(
            -20093,
            'SET NULL test failed.'
        );

    END IF;


    -- ========================================================
    -- TEST 3: NO ACTION
    -- Parent: COOPERATIVE
    -- Child: COOPERATIVE_MEMBER / other cooperative records
    -- ========================================================

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 3: NO ACTION');

    BEGIN

        -- Attempt to delete a cooperative that still has children.
        DELETE FROM cooperative
        WHERE cooperative_id = v_cooperative_id;

        -- Reaching this line means deletion was unexpectedly allowed.
        RAISE_APPLICATION_ERROR(
            -20094,
            'NO ACTION test failed: referenced cooperative was deleted.'
        );

    EXCEPTION

        WHEN OTHERS THEN

            IF SQLCODE = -2292 THEN

                DBMS_OUTPUT.PUT_LINE(
                    'PASS 3: NO ACTION rejected deletion of a referenced cooperative.'
                );

            ELSE

                RAISE;

            END IF;

    END;


    -- Confirm that the cooperative parent still exists.
    SELECT COUNT(*)
    INTO v_parent_count
    FROM cooperative
    WHERE cooperative_id = v_cooperative_id;

    IF v_parent_count <> 1 THEN

        RAISE_APPLICATION_ERROR(
            -20095,
            'NO ACTION test failed: cooperative parent was not preserved.'
        );

    END IF;


    -- ========================================================
    -- FINAL RESULT
    -- ========================================================

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('============================================');
    DBMS_OUTPUT.PUT_LINE('ALL THREE REFERENTIAL ACTION TESTS PASSED!');
    DBMS_OUTPUT.PUT_LINE('============================================');

END;
/


-- ============================================================
-- REMOVE ALL TEMPORARY TEST RECORDS
-- No test fixture is retained in the database.
-- ============================================================

ROLLBACK TO phase4_ref_action_tests;

PROMPT Temporary referential-action test records rolled back.
PROMPT Referential-action testing completed.


-- ============================================================
-- END OF SCRIPT
-- ============================================================
