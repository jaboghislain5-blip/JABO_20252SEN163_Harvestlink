/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: Verify Database Administration Privileges
*/

-- 1. Verify the current database account and PDB.
SELECT
    USER AS database_username,
    SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name
FROM dual;

-- 2. Check privileges needed to create and manage test users.
SELECT privilege
FROM session_privs
WHERE privilege IN (
    'CREATE USER',
    'ALTER USER',
    'DROP USER',
    'CREATE ROLE',
    'GRANT ANY ROLE'
)
ORDER BY privilege;

-- 3. Verify the three security roles.
SELECT role
FROM all_roles
WHERE role IN (
    'HARVESTLINK_EMPLOYEE_ROLE',
    'HARVESTLINK_MANAGER_ROLE',
    'HARVESTLINK_AUDITOR_ROLE'
)
ORDER BY role;