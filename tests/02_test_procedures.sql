-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Script: 02_test_procedures.sql
-- Purpose: Normal, boundary and invalid-input tests for the
--          five standalone Phase V procedures.
-- IMPORTANT: This script creates temporary test rows and
--            rolls all of them back at the end.
-- ============================================================

SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

PROMPT ============================================================
PROMPT PHASE V - TESTING FIVE STANDALONE PROCEDURES
PROMPT ============================================================

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS CURRENT_PDB
FROM DUAL;

DECLARE
    -- Existing synthetic HarvestLink records.
    v_cooperative_id cooperative.cooperative_id%TYPE;
    v_member_id cooperative_member.member_id%TYPE;
    v_receiving_user_id system_user.user_id%TYPE;
    v_inventory_user_id system_user.user_id%TYPE;
    v_manager_user_id system_user.user_id%TYPE;
    v_maize_id coop_crop.coop_crop_id%TYPE;
    v_beans_id coop_crop.coop_crop_id%TYPE;
    v_rice_id coop_crop.coop_crop_id%TYPE;
    v_main_location_id storage_location.location_id%TYPE;
    v_secondary_location_id storage_location.location_id%TYPE;

    -- Temporary test records.
    v_receipt_id produce_receipt.receipt_id%TYPE;
    v_receipt_detail_id receipt_detail.receipt_detail_id%TYPE;
    v_count_id physical_stock_count.count_id%TYPE;
    v_empty_count_id physical_stock_count.count_id%TYPE;
    v_maize_count_detail_id count_detail.count_detail_id%TYPE;
    v_beans_count_detail_id count_detail.count_detail_id%TYPE;
    v_maize_reconciliation_id stock_reconciliation.reconciliation_id%TYPE;
    v_beans_reconciliation_id stock_reconciliation.reconciliation_id%TYPE;

    -- Procedure output values.
    v_movement_count NUMBER;
    v_total_quantity NUMBER;
    v_movement_id stock_movement.movement_id%TYPE;
    v_source_before NUMBER;
    v_destination_before NUMBER;
    v_source_after NUMBER;
    v_destination_after NUMBER;
    v_input_quantity count_detail.counted_quantity%TYPE;
    v_count_detail_id count_detail.count_detail_id%TYPE;
    v_detail_count NUMBER;
    v_new_status physical_stock_count.count_status%TYPE;
    v_loss_id loss_record.loss_id%TYPE;
    v_confirmed_status stock_reconciliation.investigation_status%TYPE;

    -- Verification values.
    v_text_value VARCHAR2(100);
    v_number_value NUMBER;
    v_count_value NUMBER;
    v_test_code NUMBER;
    v_receipt_number VARCHAR2(30);
    v_count_number VARCHAR2(30);

    v_pass_count PLS_INTEGER := 0;
    v_fail_count PLS_INTEGER := 0;

    PROCEDURE report_pass(p_test_name IN VARCHAR2) IS
    BEGIN
        v_pass_count := v_pass_count + 1;
        DBMS_OUTPUT.PUT_LINE('PASS: ' || p_test_name);
    END report_pass;

    PROCEDURE report_fail(
        p_test_name IN VARCHAR2,
        p_details IN VARCHAR2
    ) IS
    BEGIN
        v_fail_count := v_fail_count + 1;
        DBMS_OUTPUT.PUT_LINE('FAIL: ' || p_test_name || ' - ' || p_details);
    END report_fail;

    PROCEDURE assert_number(
        p_test_name IN VARCHAR2,
        p_actual IN NUMBER,
        p_expected IN NUMBER
    ) IS
    BEGIN
        IF p_actual = p_expected THEN
            report_pass(p_test_name || ' (actual=' || TO_CHAR(p_actual) || ')');
        ELSE
            report_fail(
                p_test_name,
                'expected=' || TO_CHAR(p_expected) ||
                ', actual=' || NVL(TO_CHAR(p_actual), 'NULL')
            );
        END IF;
    END assert_number;

    PROCEDURE assert_text(
        p_test_name IN VARCHAR2,
        p_actual IN VARCHAR2,
        p_expected IN VARCHAR2
    ) IS
    BEGIN
        IF p_actual = p_expected THEN
            report_pass(p_test_name || ' (actual=' || p_actual || ')');
        ELSE
            report_fail(
                p_test_name,
                'expected=' || p_expected ||
                ', actual=' || NVL(p_actual, 'NULL')
            );
        END IF;
    END assert_text;

BEGIN
    SAVEPOINT sp_phase5_procedure_tests;

    -- --------------------------------------------------------
    -- Resolve the known synthetic cooperative records.
    -- --------------------------------------------------------

    SELECT cooperative_id
    INTO v_cooperative_id
    FROM cooperative
    WHERE cooperative_code = 'SYNTH-COOP-001';

    SELECT member_id
    INTO v_member_id
    FROM cooperative_member
    WHERE cooperative_id = v_cooperative_id
      AND member_code = 'SYN-M-001';

    SELECT user_id
    INTO v_receiving_user_id
    FROM system_user
    WHERE cooperative_id = v_cooperative_id
      AND username = 'syn_receiving_01';

    SELECT user_id
    INTO v_inventory_user_id
    FROM system_user
    WHERE cooperative_id = v_cooperative_id
      AND username = 'syn_inventory_01';

    SELECT user_id
    INTO v_manager_user_id
    FROM system_user
    WHERE cooperative_id = v_cooperative_id
      AND username = 'syn_manager_01';

    SELECT coop_crop_id
    INTO v_maize_id
    FROM coop_crop
    WHERE cooperative_id = v_cooperative_id
      AND crop_name = 'SYNTHETIC Maize';

    SELECT coop_crop_id
    INTO v_beans_id
    FROM coop_crop
    WHERE cooperative_id = v_cooperative_id
      AND crop_name = 'SYNTHETIC Beans';

    SELECT coop_crop_id
    INTO v_rice_id
    FROM coop_crop
    WHERE cooperative_id = v_cooperative_id
      AND crop_name = 'SYNTHETIC Rice';

    SELECT location_id
    INTO v_main_location_id
    FROM storage_location
    WHERE cooperative_id = v_cooperative_id
      AND location_code = 'SYN-L-001';

    SELECT location_id
    INTO v_secondary_location_id
    FROM storage_location
    WHERE cooperative_id = v_cooperative_id
      AND location_code = 'SYN-L-002';

    -- ========================================================
    -- PROCEDURE 1: PR_POST_RECEIPT
    -- ========================================================

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- PR_POST_RECEIPT ---');

    v_receipt_number := 'T' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3');

    INSERT INTO produce_receipt (
        cooperative_id,
        member_id,
        receipt_number,
        received_at,
        received_by_user_id,
        receipt_status,
        inspection_notes
    )
    VALUES (
        v_cooperative_id,
        v_member_id,
        v_receipt_number,
        SYSTIMESTAMP,
        v_receiving_user_id,
        'DRAFT',
        'PHASE V PROCEDURE TEST - TEMPORARY RECEIPT'
    )
    RETURNING receipt_id INTO v_receipt_id;

    INSERT INTO receipt_detail (
        receipt_id,
        coop_crop_id,
        accepted_quantity,
        unit_of_measure,
        quality_note
    )
    SELECT
        v_receipt_id,
        cc.coop_crop_id,
        37.500,
        cc.unit_of_measure,
        'PHASE V PROCEDURE TEST - TEMPORARY RECEIPT LINE'
    FROM coop_crop cc
    WHERE cc.coop_crop_id = v_maize_id;

    pr_post_receipt(
        v_receipt_id,
        v_main_location_id,
        v_receiving_user_id,
        v_movement_count,
        v_total_quantity
    );

    assert_number('PR_POST_RECEIPT - movement count', v_movement_count, 1);
    assert_number('PR_POST_RECEIPT - total accepted quantity', v_total_quantity, 37.5);

    SELECT receipt_status
    INTO v_text_value
    FROM produce_receipt
    WHERE receipt_id = v_receipt_id;

    assert_text('PR_POST_RECEIPT - receipt status updated', v_text_value, 'POSTED');

    SELECT COUNT(*)
    INTO v_count_value
    FROM stock_movement sm
    JOIN receipt_detail rd
        ON rd.receipt_detail_id = sm.receipt_detail_id
    WHERE rd.receipt_id = v_receipt_id
      AND sm.movement_type = 'RECEIPT';

    assert_number('PR_POST_RECEIPT - inbound movement recorded', v_count_value, 1);

    -- ========================================================
    -- PROCEDURE 2: PR_RECORD_STOCK_TRANSFER
    -- ========================================================

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- PR_RECORD_STOCK_TRANSFER ---');

    v_source_before := fn_get_stock_balance(v_maize_id, v_main_location_id);
    v_destination_before := fn_get_stock_balance(v_maize_id, v_secondary_location_id);

    pr_record_stock_transfer(
        v_maize_id,
        v_main_location_id,
        v_secondary_location_id,
        5,
        v_inventory_user_id,
        v_movement_id,
        v_source_after,
        v_destination_after
    );

    assert_number('PR_RECORD_STOCK_TRANSFER - source balance decreases by 5',
                  v_source_after, v_source_before - 5);
    assert_number('PR_RECORD_STOCK_TRANSFER - destination balance increases by 5',
                  v_destination_after, v_destination_before + 5);

    IF v_movement_id IS NOT NULL THEN
        report_pass('PR_RECORD_STOCK_TRANSFER - movement ID returned');
    ELSE
        report_fail('PR_RECORD_STOCK_TRANSFER - movement ID returned', 'NULL movement ID');
    END IF;

    BEGIN
        pr_record_stock_transfer(
            v_maize_id,
            v_main_location_id,
            v_secondary_location_id,
            99999999,
            v_inventory_user_id,
            v_movement_id,
            v_source_after,
            v_destination_after
        );

        report_fail('PR_RECORD_STOCK_TRANSFER - insufficient stock rejected',
                    'Expected application error -20210, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20210 THEN
                report_pass('PR_RECORD_STOCK_TRANSFER - insufficient stock rejected');
            ELSE
                report_fail('PR_RECORD_STOCK_TRANSFER - insufficient stock rejected', SQLERRM);
            END IF;
    END;

    -- ========================================================
    -- PROCEDURE 3: PR_RECORD_COUNT_DETAIL
    -- ========================================================

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- PR_RECORD_COUNT_DETAIL ---');

    v_count_number := 'T' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3');

    INSERT INTO physical_stock_count (
        cooperative_id,
        count_number,
        counted_at,
        count_status,
        created_by_user_id
    )
    VALUES (
        v_cooperative_id,
        v_count_number,
        SYSTIMESTAMP,
        'OPEN',
        v_inventory_user_id
    )
    RETURNING count_id INTO v_count_id;

    -- Normal input with more than three decimal places tests IN OUT rounding.
    v_input_quantity := 100.1236;

    pr_record_count_detail(
        v_count_id,
        v_main_location_id,
        v_maize_id,
        v_input_quantity,
        v_count_detail_id
    );

    assert_number('PR_RECORD_COUNT_DETAIL - IN OUT quantity rounded',
                  v_input_quantity, 100.124);

    IF v_count_detail_id IS NOT NULL THEN
        report_pass('PR_RECORD_COUNT_DETAIL - generated detail ID returned');
    ELSE
        report_fail('PR_RECORD_COUNT_DETAIL - generated detail ID returned', 'NULL detail ID');
    END IF;

    v_maize_count_detail_id := v_count_detail_id;

    SELECT counted_quantity
    INTO v_number_value
    FROM count_detail
    WHERE count_detail_id = v_maize_count_detail_id;

    assert_number('PR_RECORD_COUNT_DETAIL - rounded value stored', v_number_value, 100.124);

    -- Boundary case: zero quantity is allowed by the Phase IV CHECK constraint.
    v_input_quantity := 0;

    pr_record_count_detail(
        v_count_id,
        v_main_location_id,
        v_beans_id,
        v_input_quantity,
        v_count_detail_id
    );

    v_beans_count_detail_id := v_count_detail_id;
    assert_number('PR_RECORD_COUNT_DETAIL - zero quantity accepted', v_input_quantity, 0);

    BEGIN
        v_input_quantity := -1;
        pr_record_count_detail(
            v_count_id,
            v_main_location_id,
            v_rice_id,
            v_input_quantity,
            v_count_detail_id
        );

        report_fail('PR_RECORD_COUNT_DETAIL - negative quantity rejected',
                    'Expected application error -20307, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20307 THEN
                report_pass('PR_RECORD_COUNT_DETAIL - negative quantity rejected');
            ELSE
                report_fail('PR_RECORD_COUNT_DETAIL - negative quantity rejected', SQLERRM);
            END IF;
    END;

    -- ========================================================
    -- PROCEDURE 4: PR_SUBMIT_STOCK_COUNT
    -- ========================================================

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- PR_SUBMIT_STOCK_COUNT ---');

    pr_submit_stock_count(
        v_count_id,
        v_inventory_user_id,
        v_detail_count,
        v_new_status
    );

    assert_number('PR_SUBMIT_STOCK_COUNT - submitted detail count', v_detail_count, 2);
    assert_text('PR_SUBMIT_STOCK_COUNT - new status returned', v_new_status, 'SUBMITTED');

    SELECT count_status
    INTO v_text_value
    FROM physical_stock_count
    WHERE count_id = v_count_id;

    assert_text('PR_SUBMIT_STOCK_COUNT - database status updated', v_text_value, 'SUBMITTED');

    SELECT COUNT(*)
    INTO v_count_value
    FROM audit_log
    WHERE user_id = v_inventory_user_id
      AND entity_name = 'PHYSICAL_STOCK_COUNT'
      AND record_key = TO_CHAR(v_count_id)
      AND new_value_summary LIKE 'Count status: SUBMITTED%';

    assert_number('PR_SUBMIT_STOCK_COUNT - audit event recorded', v_count_value, 1);

    -- Edge case: submitting the same count twice must be rejected.
    BEGIN
        pr_submit_stock_count(
            v_count_id,
            v_inventory_user_id,
            v_detail_count,
            v_new_status
        );

        report_fail('PR_SUBMIT_STOCK_COUNT - already submitted count rejected',
                    'Expected application error -20403, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20403 THEN
                report_pass('PR_SUBMIT_STOCK_COUNT - already submitted count rejected');
            ELSE
                report_fail('PR_SUBMIT_STOCK_COUNT - already submitted count rejected', SQLERRM);
            END IF;
    END;

    -- Boundary case: an OPEN count without detail rows cannot be submitted.
    v_count_number := 'E' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3');

    INSERT INTO physical_stock_count (
        cooperative_id,
        count_number,
        counted_at,
        count_status,
        created_by_user_id
    )
    VALUES (
        v_cooperative_id,
        v_count_number,
        SYSTIMESTAMP,
        'OPEN',
        v_inventory_user_id
    )
    RETURNING count_id INTO v_empty_count_id;

    BEGIN
        pr_submit_stock_count(
            v_empty_count_id,
            v_inventory_user_id,
            v_detail_count,
            v_new_status
        );

        report_fail('PR_SUBMIT_STOCK_COUNT - empty count rejected',
                    'Expected application error -20404, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20404 THEN
                report_pass('PR_SUBMIT_STOCK_COUNT - empty count rejected');
            ELSE
                report_fail('PR_SUBMIT_STOCK_COUNT - empty count rejected', SQLERRM);
            END IF;
    END;

    -- ========================================================
    -- PREPARE TEST RECONCILIATIONS FOR PROCEDURE 5
    -- ========================================================

    INSERT INTO stock_reconciliation (
        count_detail_id,
        book_quantity_snapshot,
        discrepancy_status,
        investigation_status,
        investigation_findings,
        loss_confirmed
    )
    VALUES (
        v_maize_count_detail_id,
        110.124,
        'DISCREPANCY_FOUND',
        'INVESTIGATED',
        'PHASE V TEST - Manager investigated a 10 KG shortage.',
        'N'
    )
    RETURNING reconciliation_id INTO v_maize_reconciliation_id;

    INSERT INTO stock_reconciliation (
        count_detail_id,
        book_quantity_snapshot,
        discrepancy_status,
        investigation_status,
        investigation_findings,
        loss_confirmed
    )
    VALUES (
        v_beans_count_detail_id,
        5,
        'DISCREPANCY_FOUND',
        'INVESTIGATED',
        'PHASE V TEST - Manager investigated a 5 KG shortage.',
        'N'
    )
    RETURNING reconciliation_id INTO v_beans_reconciliation_id;

    -- ========================================================
    -- PROCEDURE 5: PR_CONFIRM_STOCK_LOSS
    -- ========================================================

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- PR_CONFIRM_STOCK_LOSS ---');

    pr_confirm_stock_loss(
        v_maize_reconciliation_id,
        4,
        'PHASE V TEST - Demonstration handling damage',
        v_manager_user_id,
        v_loss_id,
        v_confirmed_status
    );

    assert_text('PR_CONFIRM_STOCK_LOSS - reconciliation closed',
                v_confirmed_status, 'CLOSED');

    IF v_loss_id IS NOT NULL THEN
        report_pass('PR_CONFIRM_STOCK_LOSS - generated loss ID returned');
    ELSE
        report_fail('PR_CONFIRM_STOCK_LOSS - generated loss ID returned', 'NULL loss ID');
    END IF;

    SELECT COUNT(*)
    INTO v_count_value
    FROM loss_record
    WHERE loss_id = v_loss_id
      AND reconciliation_id = v_maize_reconciliation_id
      AND loss_quantity = 4;

    assert_number('PR_CONFIRM_STOCK_LOSS - loss record inserted', v_count_value, 1);

    SELECT investigation_status
    INTO v_text_value
    FROM stock_reconciliation
    WHERE reconciliation_id = v_maize_reconciliation_id;

    assert_text('PR_CONFIRM_STOCK_LOSS - reconciliation status updated',
                v_text_value, 'CLOSED');

    -- Invalid boundary: loss quantity cannot exceed the recorded shortage.
    BEGIN
        pr_confirm_stock_loss(
            v_beans_reconciliation_id,
            6,
            'PHASE V TEST - Quantity exceeds shortage',
            v_manager_user_id,
            v_loss_id,
            v_confirmed_status
        );

        report_fail('PR_CONFIRM_STOCK_LOSS - excessive loss quantity rejected',
                    'Expected application error -20507, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20507 THEN
                report_pass('PR_CONFIRM_STOCK_LOSS - excessive loss quantity rejected');
            ELSE
                report_fail('PR_CONFIRM_STOCK_LOSS - excessive loss quantity rejected', SQLERRM);
            END IF;
    END;

    SELECT COUNT(*)
    INTO v_count_value
    FROM loss_record
    WHERE reconciliation_id = v_beans_reconciliation_id;

    assert_number('PR_CONFIRM_STOCK_LOSS - failed confirmation inserted no loss',
                  v_count_value, 0);

    SELECT loss_confirmed
    INTO v_text_value
    FROM stock_reconciliation
    WHERE reconciliation_id = v_beans_reconciliation_id;

    assert_text('PR_CONFIRM_STOCK_LOSS - failed confirmation left reconciliation unchanged',
                v_text_value, 'N');

    -- Edge case: the same loss cannot be confirmed twice.
    BEGIN
        pr_confirm_stock_loss(
            v_maize_reconciliation_id,
            4,
            'PHASE V TEST - Duplicate confirmation attempt',
            v_manager_user_id,
            v_loss_id,
            v_confirmed_status
        );

        report_fail('PR_CONFIRM_STOCK_LOSS - duplicate confirmation rejected',
                    'Expected application error -20505, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20505 THEN
                report_pass('PR_CONFIRM_STOCK_LOSS - duplicate confirmation rejected');
            ELSE
                report_fail('PR_CONFIRM_STOCK_LOSS - duplicate confirmation rejected', SQLERRM);
            END IF;
    END;

    -- --------------------------------------------------------
    -- Final test summary, then roll back every temporary row.
    -- --------------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(CHR(10) || '--------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('PROCEDURE TEST SUMMARY');
    DBMS_OUTPUT.PUT_LINE('PASS COUNT: ' || TO_CHAR(v_pass_count));
    DBMS_OUTPUT.PUT_LINE('FAIL COUNT: ' || TO_CHAR(v_fail_count));

    ROLLBACK TO sp_phase5_procedure_tests;

    DBMS_OUTPUT.PUT_LINE('Temporary procedure test records rolled back.');
    DBMS_OUTPUT.PUT_LINE('All test changes were removed; no COMMIT was issued.');
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_phase5_procedure_tests;
        DBMS_OUTPUT.PUT_LINE('FATAL TEST SCRIPT ERROR: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('Temporary test records rolled back.');
        RAISE;
END;
/

PROMPT Phase V standalone procedure testing block completed.
