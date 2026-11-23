-- ============================================================
-- Name: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda - Cooperative Stock Reconciliation
--          and Post-Harvest Loss Monitoring System
-- Purpose: Verify my PDB, administrator, tablespaces, recovery
--          settings, ARCHIVELOG mode, and HTTPS port.
-- Run as: SYS AS SYSDBA in CDB$ROOT.
-- ============================================================

-- 1. Verify the CDB logging mode and open mode.
SELECT name, log_mode, open_mode
FROM v$database;

-- 2. Verify that my PDB is open READ WRITE.
SELECT name, open_mode
FROM v$pdbs
WHERE name = 'I_20252SEN163_JABO_HARVEST_DB';

-- 3. Verify that my PDB is saved to open automatically after restart.
SELECT con_name, state
FROM dba_pdb_saved_states
WHERE con_name = 'I_20252SEN163_JABO_HARVEST_DB';

-- 4. Verify recovery-area settings.
SELECT name, value
FROM v$parameter
WHERE name IN ('db_recovery_file_dest', 'db_recovery_file_dest_size');

-- 5. Verify the configured EM Express HTTPS port.
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS https_port
FROM dual;

-- 6. Switch into my HarvestLink PDB for PDB-level checks.
ALTER SESSION SET CONTAINER = i_20252sen163_jabo_harvest_db;

-- 7. Verify the PDB administrator and default/temp tablespaces.
SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'JABO_ADMIN';

-- 8. Verify that JABO_ADMIN has the DBA role.
SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'JABO_ADMIN'
  AND granted_role = 'DBA';

-- 9. Verify permanent data and index tablespaces.
SELECT tablespace_name,
       bytes / 1024 / 1024 AS size_mb,
       autoextensible,
       maxbytes / 1024 / 1024 AS max_size_mb
FROM dba_data_files
WHERE tablespace_name IN ('HARVEST_DATA', 'HARVEST_IDX')
ORDER BY tablespace_name;

-- 10. Verify the temporary tablespace.
SELECT tablespace_name,
       bytes / 1024 / 1024 AS size_mb,
       autoextensible,
       maxbytes / 1024 / 1024 AS max_size_mb
FROM dba_temp_files
WHERE tablespace_name = 'HARVEST_TEMP';

-- 11. Verify unlimited quotas on the data and index tablespaces.
SELECT tablespace_name, username, max_bytes
FROM dba_ts_quotas
WHERE username = 'JABO_ADMIN'
  AND tablespace_name IN ('HARVEST_DATA', 'HARVEST_IDX')
ORDER BY tablespace_name;
