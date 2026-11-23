-- ============================================================
-- Name: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda - Cooperative Stock Reconciliation
--          and Post-Harvest Loss Monitoring System
-- Purpose: Confirm my PDB administrator and DBA role.
-- Run as: SYS AS SYSDBA in CDB$ROOT.
-- ============================================================

-- Oracle created JABO_ADMIN in 01_create_pdb.sql through the
-- ADMIN USER clause. I switch into my PDB and explicitly confirm
-- that the administrator has the required DBA role.
ALTER SESSION SET CONTAINER = i_20252sen163_jabo_harvest_db;

GRANT DBA TO jabo_admin;

SELECT username, account_status
FROM dba_users
WHERE username = 'JABO_ADMIN';

SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'JABO_ADMIN'
  AND granted_role = 'DBA';
