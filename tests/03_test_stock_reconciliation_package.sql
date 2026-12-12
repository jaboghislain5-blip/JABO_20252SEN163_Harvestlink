-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Test Script: 03_test_stock_reconciliation_package.sql
-- Purpose: Test package cursor, BULK COLLECT and FORALL logic.
-- ============================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;

PROMPT ============================================================
PROMPT PHASE V - TESTING STOCK RECONCILIATION PACKAGE
PROMPT ============================================================

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS CURRENT_PDB
FROM DUAL;

DECLARE
    v_cooperative_id cooperative.cooperative_id%TYPE;
    v_user_id system_user.user_id%TYPE;
    v_location_id storage_location.location_id%TYPE;
    v_maize_id coop_crop.coop_crop_id%TYPE;
    v_beans_id coop_crop.coop_crop_id%TYPE;

    v_maize_unit coop_crop.unit_of_measure%TYPE;
    v_beans_unit coop_crop.unit_of_measure%TYPE;

    v_maize_book_balance NUMBER(14,3);
    v_beans_book_balance NUMBER(14,3);

    v_count_id physical_stock_count.count_id%TYPE;
    v_maize_detail_id count_detail.count_detail_id%TYPE;
    v_beans_detail_id count_detail.count_detail_id%TYPE;

    v_processed_count PLS_INTEGER;
    v_discrepancy_count PLS_INTEGER;

    v_second_processed_count PLS_INTEGER;
    v_second_discrepancy_count PLS_INTEGER;

    v_no_discrepancy_count NUMBER;
    v_discrepancy_pending_count NUMBER;

    v_audit_before NUMBER;
    v_audit_after_first NUMBER;
    v_audit_after_second NUMBER;

    v_parent_rows_after_rollback NUMBER;
    v_detail_rows_after_rollback NUMBER;
    v_reconciliation_rows_after_rollback NUMBER;
    v_audit_rows_after_rollback NUMBER;

    v_pass_count PLS_INTEGER := 0;
    v_fail_count PLS_INTEGER := 0;

    PROCEDURE assert_true (
        p_test_name IN VARCHAR2,
        p_condition IN BOOLEAN
    )
    IS
    BEGIN
        IF p_condition THEN
            DBMS_OUTPUT.PUT_LINE('PASS: ' || p_test_name);
            v_pass_count := v_pass_count + 1;
        ELSE
            DBMS_OUTPUT.PUT_LINE('FAIL: ' || p_test_name);
            v_fail_count := v_fail_count + 1;
        END IF;
    END assert_true;

BEGIN
    SAVEPOINT sp_test_reconciliation_package;

    DBMS_OUTPUT.PUT_LINE('--- TEST SETUP ---');

    -- Find the Phase IV synthetic cooperative.
    SELECT cooperative_id
    INTO v_cooperative_id
    FROM cooperative
    WHERE cooperative_code = 'SYNTH-COOP-001';

    -- Use the active synthetic cooperative manager.
    SELECT user_id
    INTO v_user_id
    FROM system_user
    WHERE cooperative_id = v_cooperative_id
      AND username = 'syn_manager_01'
      AND is_active = 'Y';

    -- Use the main warehouse.
    SELECT location_id
    INTO v_location_id
    FROM storage_location
    WHERE cooperative_id = v_cooperative_id
      AND location_code = 'SYN-L-001'
      AND is_active = 'Y';

    -- Find two synthetic crops.
    SELECT coop_crop_id, unit_of_measure
    INTO v_maize_id, v_maize_unit
    FROM coop_crop
    WHERE cooperative_id = v_cooperative_id
      AND crop_name = 'SYNTHETIC Maize'
      AND is_active = 'Y';

    SELECT coop_crop_id, unit_of_measure
    INTO v_beans_id, v_beans_unit
    FROM coop_crop
    WHERE cooperative_id = v_cooperative_id
      AND crop_name = 'SYNTHETIC Beans'
      AND is_active = 'Y';

    -- Calculate their current book balances.
    v_maize_book_balance := fn_get_stock_balance(
        v_maize_id,
        v_location_id
    );

    v_beans_book_balance := fn_get_stock_balance(
        v_beans_id,
        v_location_id
    );

    assert_true(
        'Synthetic maize has positive book stock',
        v_maize_book_balance > 0
    );

    assert_true(
        'Synthetic beans have more than 3 units of book stock',
        v_beans_book_balance > 3
    );

    -- Record baseline number of batch audit rows.
    SELECT COUNT(*)
    INTO v_audit_before
    FROM audit_log
    WHERE user_id = v_user_id
      AND entity_name = 'STOCK_RECONCILIATION'
      AND record_key =
          'COOPERATIVE:' || TO_CHAR(v_cooperative_id) || ':BATCH';

    -- Create a temporary OPEN stock count.
    INSERT INTO physical_stock_count (
        cooperative_id,
        count_number,
        counted_at,
        count_status,
        created_by_user_id
    )
    VALUES (
        v_cooperative_id,
        'P5-PKG-' || TO_CHAR(SYSTIMESTAMP, 'HH24MISSFF3'),
        SYSTIMESTAMP,
        'OPEN',
        v_user_id
    )
    RETURNING count_id INTO v_count_id;

    -- Maize count exactly matches book stock: no discrepancy.
    INSERT INTO count_detail (
        count_id,
        location_id,
        coop_crop_id,
        counted_quantity,
        unit_of_measure
    )
    VALUES (
        v_count_id,
        v_location_id,
        v_maize_id,
        v_maize_book_balance,
        v_maize_unit
    )
    RETURNING count_detail_id INTO v_maize_detail_id;

    -- Beans count is 3 units below book stock: discrepancy.
    INSERT INTO count_detail (
        count_id,
        location_id,
        coop_crop_id,
        counted_quantity,
        unit_of_measure
    )
    VALUES (
        v_count_id,
        v_location_id,
        v_beans_id,
        v_beans_book_balance - 3,
        v_beans_unit
    )
    RETURNING count_detail_id INTO v_beans_detail_id;

    -- Submit the temporary count for package processing.
    UPDATE physical_stock_count
    SET count_status = 'SUBMITTED'
    WHERE count_id = v_count_id;

    DBMS_OUTPUT.PUT_LINE('Temporary submitted count created.');
    DBMS_OUTPUT.PUT_LINE('--- PACKAGE PROCESSING ---');

    -- Process the two submitted count details.
    pkg_stock_reconciliation.pr_process_submitted_counts(
        p_cooperative_id => v_cooperative_id,
        p_processed_by_user_id => v_user_id,
        p_processed_count => v_processed_count,
        p_discrepancy_count => v_discrepancy_count
    );

    assert_true(
        'Package processed both submitted count details',
        v_processed_count = 2
    );

    assert_true(
        'Package found exactly one discrepancy',
        v_discrepancy_count = 1
    );

    -- Verify the matching maize count.
    SELECT COUNT(*)
    INTO v_no_discrepancy_count
    FROM stock_reconciliation
    WHERE count_detail_id = v_maize_detail_id
      AND book_quantity_snapshot = v_maize_book_balance
      AND discrepancy_status = 'NO_DISCREPANCY'
      AND investigation_status = 'NOT_REQUIRED'
      AND loss_confirmed = 'N';

    assert_true(
        'Matching maize count recorded as NO_DISCREPANCY',
        v_no_discrepancy_count = 1
    );

    -- Verify the short beans count.
    SELECT COUNT(*)
    INTO v_discrepancy_pending_count
    FROM stock_reconciliation
    WHERE count_detail_id = v_beans_detail_id
      AND book_quantity_snapshot = v_beans_book_balance
      AND discrepancy_status = 'DISCREPANCY_FOUND'
      AND investigation_status = 'PENDING'
      AND loss_confirmed = 'N';

    assert_true(
        'Short beans count recorded as DISCREPANCY_FOUND and PENDING',
        v_discrepancy_pending_count = 1
    );

    -- Verify one batch audit event was added.
    SELECT COUNT(*)
    INTO v_audit_after_first
    FROM audit_log
    WHERE user_id = v_user_id
      AND entity_name = 'STOCK_RECONCILIATION'
      AND record_key =
          'COOPERATIVE:' || TO_CHAR(v_cooperative_id) || ':BATCH';

    assert_true(
        'Package wrote one batch audit event',
        v_audit_after_first = v_audit_before + 1
    );

    DBMS_OUTPUT.PUT_LINE('--- REPEAT PROCESSING / EDGE CASE ---');

    -- A second run must not process already reconciled rows.
    pkg_stock_reconciliation.pr_process_submitted_counts(
        p_cooperative_id => v_cooperative_id,
        p_processed_by_user_id => v_user_id,
        p_processed_count => v_second_processed_count,
        p_discrepancy_count => v_second_discrepancy_count
    );

    assert_true(
        'Second run processes zero already reconciled details',
        v_second_processed_count = 0
    );

    assert_true(
        'Second run reports zero new discrepancies',
        v_second_discrepancy_count = 0
    );

    SELECT COUNT(*)
    INTO v_audit_after_second
    FROM audit_log
    WHERE user_id = v_user_id
      AND entity_name = 'STOCK_RECONCILIATION'
      AND record_key =
          'COOPERATIVE:' || TO_CHAR(v_cooperative_id) || ':BATCH';

    assert_true(
        'Second run does not create an unnecessary audit event',
        v_audit_after_second = v_audit_after_first
    );

    DBMS_OUTPUT.PUT_LINE('--- ROLLBACK VERIFICATION ---');

    -- Remove all temporary test records and batch audit events.
    ROLLBACK TO sp_test_reconciliation_package;

    SELECT COUNT(*)
    INTO v_parent_rows_after_rollback
    FROM physical_stock_count
    WHERE count_id = v_count_id;

    SELECT COUNT(*)
    INTO v_detail_rows_after_rollback
    FROM count_detail
    WHERE count_id = v_count_id;

    SELECT COUNT(*)
    INTO v_reconciliation_rows_after_rollback
    FROM stock_reconciliation
    WHERE count_detail_id IN (
        v_maize_detail_id,
        v_beans_detail_id
    );

    SELECT COUNT(*)
    INTO v_audit_rows_after_rollback
    FROM audit_log
    WHERE user_id = v_user_id
      AND entity_name = 'STOCK_RECONCILIATION'
      AND record_key =
          'COOPERATIVE:' || TO_CHAR(v_cooperative_id) || ':BATCH';

    assert_true(
        'Temporary stock count removed by rollback',
        v_parent_rows_after_rollback = 0
    );

    assert_true(
        'Temporary count details removed by rollback',
        v_detail_rows_after_rollback = 0
    );

    assert_true(
        'Temporary reconciliation records removed by rollback',
        v_reconciliation_rows_after_rollback = 0
    );

    assert_true(
        'Batch audit records returned to their original count',
        v_audit_rows_after_rollback = v_audit_before
    );

    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('PACKAGE TEST SUMMARY');
    DBMS_OUTPUT.PUT_LINE('PASS COUNT: ' || TO_CHAR(v_pass_count));
    DBMS_OUTPUT.PUT_LINE('FAIL COUNT: ' || TO_CHAR(v_fail_count));
    DBMS_OUTPUT.PUT_LINE(
        'All temporary package test data were rolled back.'
    );
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_test_reconciliation_package;
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Unexpected package test error: ' || SQLERRM
        );
        DBMS_OUTPUT.PUT_LINE(
            'Temporary test work was rolled back to the test savepoint.'
        );
        RAISE;
END;
/

PROMPT Phase V package testing block completed.
