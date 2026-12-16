-- ============================================================
-- Name: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda - Cooperative Stock Reconciliation
--          and Post-Harvest Loss Monitoring System
-- Purpose: Create and open my HarvestLink pluggable database.
-- Run as: SYS AS SYSDBA in CDB$ROOT on my local Oracle XE.
-- ============================================================

CREATE PLUGGABLE DATABASE i_20252sen163_jabo_harvest_db
    ADMIN USER jabo_admin IDENTIFIED BY "my_pdb_admin_password"
    ROLES = (DBA)
    FILE_NAME_CONVERT = (
        'C:\APP\JABO\PRODUCT\21C\ORADATA\XE\PDBSEED\',
        'C:\APP\JABO\PRODUCT\21C\ORADATA\XE\i_20252sen163_jabo_harvest_db\'
    );

ALTER PLUGGABLE DATABASE i_20252sen163_jabo_harvest_db OPEN;

ALTER PLUGGABLE DATABASE i_20252sen163_jabo_harvest_db SAVE STATE;

-- Note: The PDB administrator is created here as part of the
-- CREATE PLUGGABLE DATABASE statement.