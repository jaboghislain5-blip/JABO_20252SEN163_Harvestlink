
/*
Project: HarvestLink Rwanda
Student: JABO Ghislain
Student ID: 20252SEN163
Group: I
Phase: VI
Purpose: Enforce DML date restrictions and support controlled date testing.
*/

CREATE OR REPLACE PROCEDURE pr_enforce_dml_rule (
    p_table_name IN security_audit_log.table_name%TYPE,
    p_operation_type IN security_audit_log.operation_type%TYPE,
    p_check_date IN DATE DEFAULT TRUNC(SYSDATE)
)
IS
    v_decision VARCHAR2(200);

BEGIN
    -- STEP 1: Validate inputs.

    IF p_table_name IS NULL
       OR p_operation_type IS NULL THEN

        RAISE_APPLICATION_ERROR(
            -20761,
            'Table name and operation type are required.'
        );
    END IF;

    IF UPPER(TRIM(p_operation_type))
       NOT IN ('INSERT', 'UPDATE', 'DELETE') THEN

        RAISE_APPLICATION_ERROR(
            -20762,
            'Invalid DML operation type.'
        );
    END IF;

    -- STEP 2: Check the supplied date.
    -- Existing triggers use today's date by default.

    v_decision := fn_check_dml_restriction(p_check_date);

    -- STEP 3: Deny restricted operations.

    IF v_decision <> 'ALLOWED_WEEKEND' THEN

        -- Preserve the denied attempt using autonomous auditing.

        pr_log_security_attempt(
            p_table_name => p_table_name,
            p_operation_type => UPPER(TRIM(p_operation_type)),
            p_result => 'DENIED',
            p_details =>
                'Operation blocked by date restriction: '
                || v_decision
                || '. Date checked: '
                || TO_CHAR(TRUNC(p_check_date), 'YYYY-MM-DD')
        );

        RAISE_APPLICATION_ERROR(
            -20763,
            'ACCESS DENIED: '
            || UPPER(TRIM(p_operation_type))
            || ' on '
            || UPPER(TRIM(p_table_name))
            || ' is not permitted on '
            || TO_CHAR(TRUNC(p_check_date), 'YYYY-MM-DD')
            || '. '
            || v_decision
            || '. Employees may modify records only on weekends that are not public holidays.'
        );

    END IF;

    -- Allowed operations continue.
    -- Existing AFTER triggers record successful operations.

EXCEPTION
    WHEN OTHERS THEN

        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;

        RAISE_APPLICATION_ERROR(
            -20769,
            'PR_ENFORCE_DML_RULE failed: ' || SQLERRM
        );

END pr_enforce_dml_rule;
/

