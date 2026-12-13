
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase: VI - Advanced Programming and Auditing
-- Object: FN_CHECK_DML_RESTRICTION
-- Purpose: Check whether DML is allowed on a given date.
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- ============================================================

CREATE OR REPLACE FUNCTION fn_check_dml_restriction (
    p_check_date IN holidays.holiday_date%TYPE
        DEFAULT TRUNC(SYSDATE)
)
RETURN VARCHAR2
IS
    v_holiday_count NUMBER;
    v_holiday_name holidays.holiday_name%TYPE;

    v_check_date DATE;

BEGIN
    -- ========================================================
    -- STEP 1: VALIDATE THE DATE
    -- ========================================================

    IF p_check_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20701,
            'A date must be provided for the restriction check.'
        );
    END IF;

    v_check_date := TRUNC(p_check_date);


    -- ========================================================
    -- STEP 2: CHECK WHETHER THE DATE IS A PUBLIC HOLIDAY
    -- ========================================================

    SELECT
        COUNT(*),
        MAX(holiday_name)
    INTO
        v_holiday_count,
        v_holiday_name
    FROM holidays
    WHERE holiday_date = v_check_date;

    IF v_holiday_count > 0 THEN
        RETURN 'PUBLIC_HOLIDAY: ' || v_holiday_name;
    END IF;


    -- ========================================================
    -- STEP 3: CHECK WHETHER THE DATE IS MONDAY-FRIDAY
    --
    -- TRUNC(date, 'IW') returns Monday of the ISO week.
    -- Monday through Friday are before Monday + 5.
    -- This avoids dependence on NLS_DATE_LANGUAGE.
    -- ========================================================

    IF v_check_date < TRUNC(v_check_date, 'IW') + 5 THEN
        RETURN 'WEEKDAY';
    END IF;


    -- ========================================================
    -- STEP 4: WEEKEND AND NOT A PUBLIC HOLIDAY
    -- ========================================================

    RETURN 'ALLOWED_WEEKEND';


EXCEPTION

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;

        RAISE_APPLICATION_ERROR(
            -20709,
            'FN_CHECK_DML_RESTRICTION failed: ' || SQLERRM
        );

END fn_check_dml_restriction;
/

SHOW ERRORS FUNCTION fn_check_dml_restriction;
