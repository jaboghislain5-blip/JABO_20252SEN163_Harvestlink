# HarvestLink Rwanda — Phase III Database Creation

**Student:** JABO Ghislain  
**Student ID:** 20252SEN163  
**Group:** I  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Project:** HarvestLink Rwanda: Cooperative Stock Reconciliation and Post-Harvest Loss Monitoring System

## Database details

- **CDB:** `XE`
- **PDB:** `I_20252SEN163_JABO_HARVEST_DB`
- **PDB administrator:** `JABO_ADMIN`
- **PDB service name:** `I_20252SEN163_JABO_HARVEST_DB`
- **Data tablespace:** `HARVEST_DATA` — 100 MB initial, autoextend by 10 MB, maximum 1 GB
- **Index tablespace:** `HARVEST_IDX` — 50 MB initial, autoextend by 10 MB, maximum 500 MB
- **Temporary tablespace:** `HARVEST_TEMP` — 50 MB initial, autoextend by 10 MB, maximum 500 MB
- **ARCHIVELOG:** Enabled for the local XE CDB
- **FRA:** `C:\APP\JABO\PRODUCT\21C\ORADATA\XE\FRA`, maximum size 5 GB
- **EM Express HTTPS port:** `5563`

## Script order

1. `database/setup/01_create_pdb.sql` — creates, opens, and saves the PDB state.
2. `database/setup/02_create_user.sql` — confirms the PDB administrator and DBA role. The account is created by the `ADMIN USER` clause in script 01.
3. `database/setup/03_tablespaces.sql` — creates the three tablespaces and configures administrator defaults and quotas.
4. `database/setup/04_archive_log.sql` — configures the FRA and enables ARCHIVELOG on the local CDB. It requires SQL*Plus as SYSDBA and restarts the entire CDB. It must not be run on a shared database server.
5. `database/setup/05_verify.sql` — checks the PDB, saved state, administrator, tablespaces, quotas, recovery settings, ARCHIVELOG, and HTTPS port.

## Important execution notes

- I created my PDB administrator as part of `CREATE PLUGGABLE DATABASE`; therefore script 02 verifies and grants the DBA role rather than trying to create the same username a second time.
- In script 01, I left a password placeholder rather than committing the lab password to the repository. I replace it locally before re-running the script.
- I run script 03 using the `HARVESTLINK_ADMIN` connection to the HarvestLink PDB.
- I run scripts 01, 02, 04, and 05 as SYSDBA in the appropriate CDB/PDB context described in each script header.
- ARCHIVELOG is CDB-wide, not a PDB-specific setting. Enabling it requires a full CDB shutdown and mount operation.

## Evidence screenshots

I store my screenshots in the project `screenshots/` folder. Recommended filenames:

- `01_pdb_open_read_write.png`
- `02_admin_connection.png`
- `03_tablespaces_configuration.png`
- `04_archivelog_list.png`
- `05_archivelog_database_verification.png`
- `06_pdb_open_modes.png`
- `07_em_express_dashboard.png`

I capture the query and its result together where possible, and include the relevant connection name or browser address in the screenshot.
