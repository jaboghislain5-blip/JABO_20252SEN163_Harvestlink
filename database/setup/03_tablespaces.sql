-- ============================================================
-- Name: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda - Cooperative Stock Reconciliation
--          and Post-Harvest Loss Monitoring System
-- Purpose: Create and configure my three HarvestLink tablespaces.
-- Run as: JABO_ADMIN using the HARVESTLINK_ADMIN connection
--         to the I_20252SEN163_JABO_HARVEST_DB service.
-- ============================================================

CREATE TABLESPACE harvest_data
    DATAFILE 'C:\APP\JABO\PRODUCT\21C\ORADATA\XE\i_20252sen163_jabo_harvest_db\harvest_data01.dbf'
    SIZE 100M
    AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE harvest_idx
    DATAFILE 'C:\APP\JABO\PRODUCT\21C\ORADATA\XE\i_20252sen163_jabo_harvest_db\harvest_idx01.dbf'
    SIZE 50M
    AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE harvest_temp
    TEMPFILE 'C:\APP\JABO\PRODUCT\21C\ORADATA\XE\i_20252sen163_jabo_harvest_db\harvest_temp01.dbf'
    SIZE 50M
    AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER jabo_admin DEFAULT TABLESPACE harvest_data;
ALTER USER jabo_admin TEMPORARY TABLESPACE harvest_temp;
ALTER USER jabo_admin QUOTA UNLIMITED ON harvest_data;
ALTER USER jabo_admin QUOTA UNLIMITED ON harvest_idx;
