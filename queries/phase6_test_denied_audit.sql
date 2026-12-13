/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: Test Denied DML Auditing
*/

DECLARE
    v_denied BOOLEAN := FALSE;
BEGIN
    -- Temporarily register today's date as a test holiday.
    INSERT INTO holidays (
        holiday_date,
        holiday_name,
        description,
        created_by
    )
    VALUES (
        TRUNC(SYSDATE),
        'PHASE6 TEMPORARY AUDIT TEST',
        'Temporary holiday used only to test denied DML auditing.',
        USER
    );

    COMMIT;

    -- Attempt an UPDATE that should be denied.
    BEGIN
        UPDATE produce_receipt
        SET receipt_id = receipt_id
        WHERE 1 = 0;

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20763 THEN
                v_denied := TRUE;
            ELSE
                DELETE FROM holidays
                WHERE holiday_name = 'PHASE6 TEMPORARY AUDIT TEST'
                  AND holiday_date = TRUNC(SYSDATE);

                COMMIT;
                RAISE;
            END IF;
    END;

    -- Remove the temporary holiday.
    DELETE FROM holidays
    WHERE holiday_name = 'PHASE6 TEMPORARY AUDIT TEST'
      AND holiday_date = TRUNC(SYSDATE);

    COMMIT;

    IF v_denied THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: DML operation was denied as expected.'
        );
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Temporary holiday was removed.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20801,
            'FAIL: DML operation was not denied.'
        );
    END IF;
END;
/

-- Verify that the denied attempt was permanently recorded.
SELECT
    security_audit_id,
    database_username,
    application_user,
    table_name,
    operation_type,
    result,
    details
FROM security_audit_log
WHERE table_name = 'PRODUCE_RECEIPT'
  AND operation_type = 'UPDATE'
ORDER BY security_audit_id DESC;