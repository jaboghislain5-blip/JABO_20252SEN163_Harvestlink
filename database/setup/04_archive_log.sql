-- ============================================================
-- Name: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda - Cooperative Stock Reconciliation
--          and Post-Harvest Loss Monitoring System
-- Purpose: Configure the recovery area and enable ARCHIVELOG
--          for my local Oracle XE container database.
-- Run as: SYS AS SYSDBA in CDB$ROOT using SQL*Plus.
-- IMPORTANT: This script restarts the entire XE CDB.
-- ============================================================

-- ARCHIVELOG is a container-database (CDB) logging mode, not a
-- per-PDB setting. The redo log files belong to the CDB, so the
-- logging mode applies to the whole CDB and all its PDBs. A PDB
-- cannot independently switch the CDB between ARCHIVELOG and
-- NOARCHIVELOG. This change requires a CDB shutdown and mount.

ALTER SYSTEM SET DB_RECOVERY_FILE_DEST_SIZE = 5G SCOPE = BOTH;

ALTER SYSTEM SET DB_RECOVERY_FILE_DEST =
    'C:\APP\JABO\PRODUCT\21C\ORADATA\XE\FRA'
    SCOPE = BOTH;

-- These SQL*Plus commands must be run in order in the local
-- SQL*Plus session. Do not run this script on a shared server.
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;

ARCHIVE LOG LIST;

SELECT name, log_mode, open_mode
FROM v$database;
