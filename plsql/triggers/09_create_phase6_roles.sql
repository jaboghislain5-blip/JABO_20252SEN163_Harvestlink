/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: Recreate Security Roles
*/

CREATE ROLE HARVESTLINK_EMPLOYEE_ROLE;

CREATE ROLE HARVESTLINK_MANAGER_ROLE;

CREATE ROLE HARVESTLINK_AUDITOR_ROLE;

-- Verify role creation.
SELECT role
FROM dba_roles
WHERE role IN (
    'HARVESTLINK_EMPLOYEE_ROLE',
    'HARVESTLINK_MANAGER_ROLE',
    'HARVESTLINK_AUDITOR_ROLE'
)
ORDER BY role;