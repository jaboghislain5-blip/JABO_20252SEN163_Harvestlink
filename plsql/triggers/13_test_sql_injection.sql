/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: SQL Injection Prevention Test
*/

SET SERVEROUTPUT ON;

DECLARE
    v_user_input VARCHAR2(100) := '1 OR 1=1';
    v_unsafe_sql VARCHAR2(500);
    v_safe_count NUMBER;
BEGIN
    -- 1. Demonstrate the unsafe SQL construction.
    v_unsafe_sql :=
        'SELECT COUNT(*) FROM JABO_ADMIN.PRODUCE_RECEIPT ' ||
        'WHERE TO_CHAR(RECEIPT_ID) = ''' ||
        v_user_input || '''';

    DBMS_OUTPUT.PUT_LINE('UNSAFE SQL CONSTRUCTION:');
    DBMS_OUTPUT.PUT_LINE(v_unsafe_sql);

    -- 2. Execute the query safely using a bind variable.
    EXECUTE IMMEDIATE
        'SELECT COUNT(*) FROM JABO_ADMIN.PRODUCE_RECEIPT ' ||
        'WHERE TO_CHAR(RECEIPT_ID) = :input_value'
    INTO v_safe_count
    USING v_user_input;

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('SAFE BIND VARIABLE TEST:');
    DBMS_OUTPUT.PUT_LINE(
        'Rows returned: ' || TO_CHAR(v_safe_count)
    );

    IF v_safe_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Injection input was treated as ordinary data.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'REVIEW: Unexpected matching records.'
        );
    END IF;
END;
/