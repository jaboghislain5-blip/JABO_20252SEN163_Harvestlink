/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: Test User Account Setup
*/

-- 1. Create an employee test account.
CREATE USER HL_EMPLOYEE_TEST
IDENTIFIED BY "your_employee_test_password"
DEFAULT TABLESPACE HARVEST_DATA
TEMPORARY TABLESPACE TEMP;

-- 2. Create a manager test account.
CREATE USER HL_MANAGER_TEST
IDENTIFIED BY "your_manager_test_password"
DEFAULT TABLESPACE HARVEST_DATA
TEMPORARY TABLESPACE TEMP;

-- 3. Create an auditor test account.
CREATE USER HL_AUDITOR_TEST
IDENTIFIED BY "your_auditor_test_password"
DEFAULT TABLESPACE HARVEST_DATA
TEMPORARY TABLESPACE TEMP;

-- 4. Create an account without application table privileges.
CREATE USER HL_RESTRICTED_TEST
IDENTIFIED BY "your_restricted_test_password"
DEFAULT TABLESPACE HARVEST_DATA
TEMPORARY TABLESPACE TEMP;


-- Allow all four accounts to connect.
ALTER USER HL_RESTRICTED_TEST DEFAULT ROLE NONE;
GRANT CREATE SESSION TO HL_EMPLOYEE_TEST;
GRANT CREATE SESSION TO HL_MANAGER_TEST;
GRANT CREATE SESSION TO HL_AUDITOR_TEST;
GRANT CREATE SESSION TO HL_RESTRICTED_TEST;


-- Assign the appropriate application roles.
GRANT HARVESTLINK_EMPLOYEE_ROLE TO HL_EMPLOYEE_TEST;
GRANT HARVESTLINK_MANAGER_ROLE TO HL_MANAGER_TEST;
GRANT HARVESTLINK_AUDITOR_ROLE TO HL_AUDITOR_TEST;


-- Make the assigned roles the default roles.
ALTER USER HL_EMPLOYEE_TEST
DEFAULT ROLE HARVESTLINK_EMPLOYEE_ROLE;

ALTER USER HL_MANAGER_TEST
DEFAULT ROLE HARVESTLINK_MANAGER_ROLE;

ALTER USER HL_AUDITOR_TEST
DEFAULT ROLE HARVESTLINK_AUDITOR_ROLE;

-- The restricted account has no application role.
ALTER USER HL_RESTRICTED_TEST DEFAULT ROLE NONE;


-- Verify the accounts.
SELECT
    username,
    account_status,
    default_tablespace
FROM dba_users
WHERE username IN (
    'HL_EMPLOYEE_TEST',
    'HL_MANAGER_TEST',
    'HL_AUDITOR_TEST',
    'HL_RESTRICTED_TEST'
)
ORDER BY username;


--=============================
-- 1. Confirm the current user and PDB.
SELECT
    USER AS database_username,
    SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name
FROM dual;

-- 2. Check whether the three roles exist in this PDB.
SELECT
    role,
    common
FROM dba_roles
WHERE role LIKE 'HARVESTLINK%'
ORDER BY role;