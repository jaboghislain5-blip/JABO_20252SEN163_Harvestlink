/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: Assign Roles to Test Users
*/

-- Assign application roles.
GRANT HARVESTLINK_EMPLOYEE_ROLE TO HL_EMPLOYEE_TEST;

GRANT HARVESTLINK_MANAGER_ROLE TO HL_MANAGER_TEST;

GRANT HARVESTLINK_AUDITOR_ROLE TO HL_AUDITOR_TEST;


-- Make the assigned roles active by default.
ALTER USER HL_EMPLOYEE_TEST
DEFAULT ROLE HARVESTLINK_EMPLOYEE_ROLE;

ALTER USER HL_MANAGER_TEST
DEFAULT ROLE HARVESTLINK_MANAGER_ROLE;

ALTER USER HL_AUDITOR_TEST
DEFAULT ROLE HARVESTLINK_AUDITOR_ROLE;

-- The restricted account receives no application role.
ALTER USER HL_RESTRICTED_TEST
DEFAULT ROLE NONE;


-- Verify role assignments.
SELECT
    grantee,
    granted_role,
    default_role
FROM dba_role_privs
WHERE grantee IN (
    'HL_EMPLOYEE_TEST',
    'HL_MANAGER_TEST',
    'HL_AUDITOR_TEST',
    'HL_RESTRICTED_TEST'
)
ORDER BY grantee, granted_role;