
-- ============================================================
-- Script: 08_constraint_tests.sql
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda
-- Course: INSY 8311 - Database Development with PL/SQL
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- Purpose: Test PK, FK, NOT NULL, UNIQUE and CHECK constraints.
-- ============================================================

SET SERVEROUTPUT ON SIZE UNLIMITED;

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

PROMPT ================================================
PROMPT HARVESTLINK RWANDA - CONSTRAINT TESTING
PROMPT ================================================


-- ============================================================
-- PART 1: VERIFY THE DATABASE CONNECTION
-- ============================================================

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS current_pdb
FROM dual;


-- ============================================================
-- PART 2: TEST ALL FIVE CONSTRAINT TYPES
-- ============================================================

DECLARE
    v_existing_province_id NUMBER(10);
    v_existing_province_name VARCHAR2(100);
    v_missing_province_id NUMBER(10);
    v_error_message VARCHAR2(4000);
    v_error_code NUMBER;

BEGIN

    DBMS_OUTPUT.PUT_LINE('Starting constraint tests...');
    DBMS_OUTPUT.PUT_LINE(' ');


    -- --------------------------------------------------------
    -- TEST 1: PRIMARY KEY
    -- Attempt to insert an existing province ID.
    -- Expected error: ORA-00001 / PK_PROVINCE
    -- --------------------------------------------------------

    SELECT MIN(province_id)
    INTO v_existing_province_id
    FROM province;

    IF v_existing_province_id IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20080,
            'No province records found. Load the survey data first.'
        );
    END IF;

    SAVEPOINT sp_pk_test;

    BEGIN

        INSERT INTO province (
            province_id,
            province_name
        )
        VALUES (
            v_existing_province_id,
            'PHASE4_PRIMARY_KEY_TEST'
        );

        -- If the insert unexpectedly succeeds, undo it.
        ROLLBACK TO sp_pk_test;

        RAISE_APPLICATION_ERROR(
            -20081,
            'FAILED: Duplicate primary key was accepted.'
        );

    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN

            v_error_message := SQLERRM;

            IF INSTR(UPPER(v_error_message), 'PK_PROVINCE') = 0 THEN
                RAISE_APPLICATION_ERROR(
                    -20082,
                    'Unexpected unique constraint caused the PK test failure: '
                    || v_error_message
                );
            END IF;

            DBMS_OUTPUT.PUT_LINE(
                'PASS 1: PRIMARY KEY rejected a duplicate province ID.'
            );

    END;


    -- --------------------------------------------------------
    -- TEST 2: FOREIGN KEY
    -- Attempt to insert a district with a nonexistent province.
    -- Expected error: ORA-02291 / FK_DISTRICT_PROVINCE
    -- --------------------------------------------------------

    SELECT NVL(MAX(province_id), 0) + 100
    INTO v_missing_province_id
    FROM province;

    SAVEPOINT sp_fk_test;

    BEGIN

        INSERT INTO district (
            province_id,
            source_district_label
        )
        VALUES (
            v_missing_province_id,
            'PHASE4_FOREIGN_KEY_TEST'
        );

        ROLLBACK TO sp_fk_test;

        RAISE_APPLICATION_ERROR(
            -20083,
            'FAILED: Invalid foreign key was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN

            v_error_code := SQLCODE;
            v_error_message := SQLERRM;

            IF v_error_code = -2291
               AND INSTR(UPPER(v_error_message), 'FK_DISTRICT_PROVINCE') > 0
            THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS 2: FOREIGN KEY rejected a nonexistent province.'
                );
            ELSE
                RAISE;
            END IF;

    END;


    -- --------------------------------------------------------
    -- TEST 3: NOT NULL
    -- Attempt to insert a province without its name.
    -- Expected error: ORA-01400
    -- --------------------------------------------------------

    SAVEPOINT sp_nn_test;

    BEGIN

        INSERT INTO province (
            province_name
        )
        VALUES (
            NULL
        );

        ROLLBACK TO sp_nn_test;

        RAISE_APPLICATION_ERROR(
            -20084,
            'FAILED: NULL was accepted in a mandatory column.'
        );

    EXCEPTION
        WHEN OTHERS THEN

            v_error_code := SQLCODE;

            IF v_error_code = -1400 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS 3: NOT NULL rejected a missing province name.'
                );
            ELSE
                RAISE;
            END IF;

    END;


    -- --------------------------------------------------------
    -- TEST 4: UNIQUE
    -- Attempt to insert an existing province name.
    -- Expected error: ORA-00001 / UQ_PROVINCE_NAME
    -- --------------------------------------------------------

    SELECT MIN(province_name)
    INTO v_existing_province_name
    FROM province;

    SAVEPOINT sp_uq_test;

    BEGIN

        INSERT INTO province (
            province_name
        )
        VALUES (
            v_existing_province_name
        );

        ROLLBACK TO sp_uq_test;

        RAISE_APPLICATION_ERROR(
            -20085,
            'FAILED: Duplicate province name was accepted.'
        );

    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN

            v_error_message := SQLERRM;

            IF INSTR(UPPER(v_error_message), 'UQ_PROVINCE_NAME') = 0 THEN
                RAISE_APPLICATION_ERROR(
                    -20086,
                    'Unexpected unique constraint caused the test failure: '
                    || v_error_message
                );
            END IF;

            DBMS_OUTPUT.PUT_LINE(
                'PASS 4: UNIQUE rejected a duplicate province name.'
            );

    END;


    -- --------------------------------------------------------
    -- TEST 5: CHECK
    -- Attempt to insert an invalid cooperative status.
    -- Expected error: ORA-02290 / CK_COOPERATIVE_STATUS
    -- --------------------------------------------------------

    SAVEPOINT sp_ck_test;

    BEGIN

        INSERT INTO cooperative (
            cooperative_code,
            cooperative_name,
            status
        )
        VALUES (
            'P4_CK_TEST_' ||
                TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3'),
            'Phase IV CHECK Test',
            'INVALID_STATUS'
        );

        ROLLBACK TO sp_ck_test;

        RAISE_APPLICATION_ERROR(
            -20087,
            'FAILED: Invalid cooperative status was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN

            v_error_code := SQLCODE;
            v_error_message := SQLERRM;

            IF v_error_code = -2290
               AND INSTR(UPPER(v_error_message), 'CK_COOPERATIVE_STATUS') > 0
            THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS 5: CHECK rejected an invalid cooperative status.'
                );
            ELSE
                RAISE;
            END IF;

    END;


    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('============================================');
    DBMS_OUTPUT.PUT_LINE('ALL FIVE CONSTRAINT TESTS PASSED!');
    DBMS_OUTPUT.PUT_LINE('============================================');

END;
/


-- ============================================================
-- PART 3: VERIFY THE TESTED CONSTRAINTS
-- ============================================================

PROMPT Checking constraint status...

SELECT
    table_name,
    constraint_name,
    constraint_type,
    status,
    validated
FROM user_constraints
WHERE constraint_name IN (
    'PK_PROVINCE',
    'FK_DISTRICT_PROVINCE',
    'NN_PROVINCE_NAME',
    'UQ_PROVINCE_NAME',
    'CK_COOPERATIVE_STATUS'
)
ORDER BY table_name, constraint_name;


-- ============================================================
-- END OF SCRIPT
-- ============================================================
