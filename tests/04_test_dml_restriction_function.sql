
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Phase: VI - Advanced Programming and Auditing
-- Test: FN_CHECK_DML_RESTRICTION
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- ============================================================

SET SERVEROUTPUT ON;

DECLARE
    v_weekday_result VARCHAR2(200);
    v_weekend_result VARCHAR2(200);
    v_holiday_result VARCHAR2(200);
    v_null_result VARCHAR2(200);

    v_pass_count NUMBER := 0;
    v_fail_count NUMBER := 0;

    PROCEDURE record_test (
        p_test_name IN VARCHAR2,
        p_passed IN BOOLEAN,
        p_actual IN VARCHAR2
    )
    IS
    BEGIN
        IF p_passed THEN
            DBMS_OUTPUT.PUT_LINE('PASS: ' || p_test_name);
            v_pass_count := v_pass_count + 1;
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: ' || p_test_name ||
                ' (actual=' || NVL(p_actual, 'NULL') || ')'
            );
            v_fail_count := v_fail_count + 1;
        END IF;
    END record_test;

BEGIN
    SAVEPOINT sp_test_date_restriction;

    DBMS_OUTPUT.PUT_LINE(
        'PHASE VI - TESTING DATE RESTRICTION FUNCTION'
    );

    -- Confirm the active PDB.
    DBMS_OUTPUT.PUT_LINE(
        'PDB: ' || SYS_CONTEXT('USERENV', 'CON_NAME')
    );

    -- 1. Insert a temporary holiday in the upcoming month.
    INSERT INTO holidays (
        holiday_date,
        holiday_name,
        description,
        created_by
    )
    VALUES (
        DATE '2027-01-02',
        'PHASE VI TEST HOLIDAY',
        'Temporary holiday used for Phase VI testing.',
        USER
    );

    -- 2. Test a weekday.
    v_weekday_result := fn_check_dml_restriction(
        DATE '2026-12-14'
    );

    record_test(
        'Monday is classified as WEEKDAY',
        v_weekday_result = 'WEEKDAY',
        v_weekday_result
    );

    -- 3. Test a weekend.
    v_weekend_result := fn_check_dml_restriction(
        DATE '2026-12-13'
    );

    record_test(
        'Sunday without a holiday is allowed',
        v_weekend_result = 'ALLOWED_WEEKEND',
        v_weekend_result
    );

    -- 4. Test a public holiday.
    v_holiday_result := fn_check_dml_restriction(
        DATE '2027-01-02'
    );

    record_test(
        'Public holiday is classified correctly',
        v_holiday_result = 'PUBLIC_HOLIDAY: PHASE VI TEST HOLIDAY',
        v_holiday_result
    );

    -- 5. Test NULL input.
    BEGIN
        v_null_result := fn_check_dml_restriction(NULL);

        record_test(
            'NULL date is rejected',
            FALSE,
            v_null_result
        );

    EXCEPTION
        WHEN OTHERS THEN
            record_test(
                'NULL date is rejected',
                SQLCODE = -20701,
                SQLERRM
            );
    END;

    -- Remove the temporary holiday.
    ROLLBACK TO sp_test_date_restriction;

    DBMS_OUTPUT.PUT_LINE('------------------------------------');
    DBMS_OUTPUT.PUT_LINE('PASS COUNT: ' || v_pass_count);
    DBMS_OUTPUT.PUT_LINE('FAIL COUNT: ' || v_fail_count);
    DBMS_OUTPUT.PUT_LINE(
        'Temporary holiday record rolled back.'
    );
    DBMS_OUTPUT.PUT_LINE('------------------------------------');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_test_date_restriction;
        DBMS_OUTPUT.PUT_LINE(
            'Unexpected test error: ' || SQLERRM
        );
        RAISE;
END;
/
