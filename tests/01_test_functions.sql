-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Script: 01_test_functions.sql
-- Purpose: Normal, boundary and invalid-input tests for the
--          four standalone Phase V functions.
-- IMPORTANT: Temporary receipt records are rolled back.
-- ============================================================

SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

PROMPT ============================================================
PROMPT PHASE V - TESTING FOUR STANDALONE FUNCTIONS
PROMPT ============================================================

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS CURRENT_PDB
FROM DUAL;

DECLARE
    v_cooperative_id cooperative.cooperative_id%TYPE;
    v_member_id cooperative_member.member_id%TYPE;
    v_receiving_user_id system_user.user_id%TYPE;
    v_maize_id coop_crop.coop_crop_id%TYPE;
    v_main_location_id storage_location.location_id%TYPE;
    v_empty_receipt_id produce_receipt.receipt_id%TYPE;
    v_detail_receipt_id produce_receipt.receipt_id%TYPE;
    v_posted_receipt_id produce_receipt.receipt_id%TYPE;
    v_test_receipt_number VARCHAR2(30);

    v_number_result NUMBER;
    v_text_result VARCHAR2(30);

    PROCEDURE report_pass(p_test_name IN VARCHAR2) IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE('PASS: ' || p_test_name);
    END report_pass;

    PROCEDURE report_fail(
        p_test_name IN VARCHAR2,
        p_details IN VARCHAR2
    ) IS
    BEGIN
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
    SAVEPOINT sp_phase5_function_tests;

    -- Resolve the synthetic test records by business keys.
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

    SELECT coop_crop_id
    INTO v_maize_id
    FROM coop_crop
    WHERE cooperative_id = v_cooperative_id
      AND crop_name = 'SYNTHETIC Maize';

    SELECT location_id
    INTO v_main_location_id
    FROM storage_location
    WHERE cooperative_id = v_cooperative_id
      AND location_code = 'SYN-L-001';

    -- --------------------------------------------------------
    -- FUNCTION 1: FN_GET_STOCK_BALANCE
    -- --------------------------------------------------------

    v_number_result := fn_get_stock_balance(
        v_maize_id,
        v_main_location_id
    );
    assert_number('FN_GET_STOCK_BALANCE - maize in main warehouse',
                  v_number_result, 1310);

    SELECT location_id
    INTO v_number_result
    FROM storage_location
    WHERE cooperative_id = v_cooperative_id
      AND location_code = 'SYN-L-003';

    assert_number(
        'FN_GET_STOCK_BALANCE - location with no movements',
        fn_get_stock_balance(v_maize_id, v_number_result),
        0
    );

    BEGIN
        v_number_result := fn_get_stock_balance(-999999, v_main_location_id);
        report_fail('FN_GET_STOCK_BALANCE - invalid crop ID',
                    'Expected application error -20051, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20051 THEN
                report_pass('FN_GET_STOCK_BALANCE - invalid crop ID rejected');
            ELSE
                report_fail('FN_GET_STOCK_BALANCE - invalid crop ID', SQLERRM);
            END IF;
    END;

    BEGIN
        v_number_result := fn_get_stock_balance(v_maize_id, -999998);
        report_fail('FN_GET_STOCK_BALANCE - invalid location ID',
                    'Expected application error -20052, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20052 THEN
                report_pass('FN_GET_STOCK_BALANCE - invalid location ID rejected');
            ELSE
                report_fail('FN_GET_STOCK_BALANCE - invalid location ID', SQLERRM);
            END IF;
    END;

    -- --------------------------------------------------------
    -- FUNCTION 2: FN_GET_RECEIPT_TOTAL
    -- --------------------------------------------------------

    SELECT receipt_id
    INTO v_empty_receipt_id
    FROM produce_receipt
    WHERE cooperative_id = v_cooperative_id
      AND receipt_number = 'SYN-REC-001';

    assert_number(
        'FN_GET_RECEIPT_TOTAL - first synthetic receipt',
        fn_get_receipt_total(v_empty_receipt_id),
        650
    );

    -- Create a temporary DRAFT receipt with no detail rows.
    v_test_receipt_number :=
        'T' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3');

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
        v_test_receipt_number,
        SYSTIMESTAMP,
        v_receiving_user_id,
        'DRAFT',
        'PHASE V FUNCTION TEST - TEMPORARY RECORD'
    )
    RETURNING receipt_id INTO v_empty_receipt_id;

    assert_number(
        'FN_GET_RECEIPT_TOTAL - receipt with no detail rows',
        fn_get_receipt_total(v_empty_receipt_id),
        0
    );

    BEGIN
        v_number_result := fn_get_receipt_total(-999997);
        report_fail('FN_GET_RECEIPT_TOTAL - invalid receipt ID',
                    'Expected application error -20061, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20061 THEN
                report_pass('FN_GET_RECEIPT_TOTAL - invalid receipt ID rejected');
            ELSE
                report_fail('FN_GET_RECEIPT_TOTAL - invalid receipt ID', SQLERRM);
            END IF;
    END;

    -- --------------------------------------------------------
    -- FUNCTION 3: FN_COOP_LOSS_TOTAL
    -- --------------------------------------------------------

    assert_number(
        'FN_COOP_LOSS_TOTAL - confirmed KG losses on 7 Dec 2026',
        fn_coop_loss_total(
            v_cooperative_id,
            'KG',
            TIMESTAMP '2026-12-07 00:00:00',
            TIMESTAMP '2026-12-08 00:00:00'
        ),
        43
    );

    assert_number(
        'FN_COOP_LOSS_TOTAL - unit with no matching losses',
        fn_coop_loss_total(
            v_cooperative_id,
            'TEST_UNIT',
            TIMESTAMP '2026-12-07 00:00:00',
            TIMESTAMP '2026-12-08 00:00:00'
        ),
        0
    );

    BEGIN
        v_number_result := fn_coop_loss_total(
            v_cooperative_id,
            'KG',
            TIMESTAMP '2026-12-08 00:00:00',
            TIMESTAMP '2026-12-08 00:00:00'
        );
        report_fail('FN_COOP_LOSS_TOTAL - invalid date period',
                    'Expected application error -20074, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20074 THEN
                report_pass('FN_COOP_LOSS_TOTAL - invalid date period rejected');
            ELSE
                report_fail('FN_COOP_LOSS_TOTAL - invalid date period', SQLERRM);
            END IF;
    END;

    -- --------------------------------------------------------
    -- FUNCTION 4: FN_CAN_POST_RECEIPT
    -- --------------------------------------------------------

    SELECT receipt_id
    INTO v_posted_receipt_id
    FROM produce_receipt
    WHERE cooperative_id = v_cooperative_id
      AND receipt_number = 'SYN-REC-001';

    assert_text(
        'FN_CAN_POST_RECEIPT - already posted receipt',
        fn_can_post_receipt(v_posted_receipt_id),
        'N'
    );

    -- Empty temporary draft receipt must not be postable.
    assert_text(
        'FN_CAN_POST_RECEIPT - draft receipt without details',
        fn_can_post_receipt(v_empty_receipt_id),
        'N'
    );

    -- Create a second temporary DRAFT receipt with one detail line.
    v_test_receipt_number :=
        'D' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3');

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
        v_test_receipt_number,
        SYSTIMESTAMP,
        v_receiving_user_id,
        'DRAFT',
        'PHASE V FUNCTION TEST - TEMPORARY RECORD'
    )
    RETURNING receipt_id INTO v_detail_receipt_id;

    INSERT INTO receipt_detail (
        receipt_id,
        coop_crop_id,
        accepted_quantity,
        unit_of_measure,
        quality_note
    )
    SELECT
        v_detail_receipt_id,
        cc.coop_crop_id,
        1,
        cc.unit_of_measure,
        'PHASE V FUNCTION TEST - TEMPORARY DETAIL'
    FROM coop_crop cc
    WHERE cc.coop_crop_id = v_maize_id;

    assert_text(
        'FN_CAN_POST_RECEIPT - draft receipt with a detail line',
        fn_can_post_receipt(v_detail_receipt_id),
        'Y'
    );

    BEGIN
        v_text_result := fn_can_post_receipt(-999996);
        report_fail('FN_CAN_POST_RECEIPT - invalid receipt ID',
                    'Expected application error -20081, but no error was raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20081 THEN
                report_pass('FN_CAN_POST_RECEIPT - invalid receipt ID rejected');
            ELSE
                report_fail('FN_CAN_POST_RECEIPT - invalid receipt ID', SQLERRM);
            END IF;
    END;

    -- Remove all temporary test receipts and their detail rows.
    ROLLBACK TO sp_phase5_function_tests;

    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Function test script completed.');
    DBMS_OUTPUT.PUT_LINE('Temporary test records rolled back.');
    DBMS_OUTPUT.PUT_LINE('Review all PASS/FAIL lines above.');
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_phase5_function_tests;
        DBMS_OUTPUT.PUT_LINE('TEST SCRIPT ERROR: ' || SQLERRM);
        RAISE;
END;
/

PROMPT Phase V function testing block completed.
