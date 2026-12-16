# HARVESTLINK RWANDA
## Cooperative Stock Reconciliation and Post-Harvest Loss Monitoring System

![Oracle](https://img.shields.io/badge/Database-Oracle%2021c-red)
![PL/SQL](https://img.shields.io/badge/Language-PL%2FSQL-blue)
![Power BI](https://img.shields.io/badge/Analytics-Power%20BI-yellow)
![Project](https://img.shields.io/badge/Status-Phase%20VII%20Finalization-success)

---

## 1. Project Identity

| Item | Details |
|---|---|
| Project title | HarvestLink Rwanda |
| Student | JABO Ghislain |
| Student ID | 20252SEN163 |
| Group | I |
| Institution | Adventist University of Central Africa (AUCA) |
| Course | INSY 8311 â€” Database Development with PL/SQL |
| Instructor | Eric Maniraguha |
| CDB | XE |
| PDB | `I_20252SEN163_JABO_HARVEST_DB` |
| Database administrator | `JABO_ADMIN` |
| Database version | Oracle Database 21c XE |

**GitHub repository:**
https://github.com/jaboghislain5-blip/JABO_20252SEN163_Harvestlink

## 2. Project Overview

HarvestLink Rwanda is an Oracle database system designed to support agricultural cooperatives in recording produce receipts, monitoring stock movements, reconciling recorded inventory with physical stock, and documenting post-harvest losses.

The system combines relational database design, PL/SQL business logic, database triggers, security controls, auditing and analytical reporting.

Microsoft Power BI provides an interactive analytics dashboard connected to approved reporting views in the Oracle database.

The project distinguishes between real NISR agricultural survey observations and separately labelled synthetic cooperative operational records used for system testing and demonstration.

## 3. Problem Statement

Agricultural cooperatives need reliable ways to manage produce receipts, track inventory movements, document post-harvest losses and identify differences between recorded inventory and physical stock.

Without a centralized and auditable database system, it becomes difficult to maintain consistent records, investigate stock discrepancies and generate useful management reports.

HarvestLink Rwanda addresses this problem by implementing an Oracle-based cooperative stock management and reconciliation database with PL/SQL-enforced business rules, security auditing and analytical reporting.

## 4. Main Objective

To design and implement an Oracle database system for auditable cooperative stock reconciliation and post-harvest loss monitoring.

## 5. Specific Objectives

- Record produce receipts, stock movements and losses with relevant dates, quantities and reasons.
- Calculate recorded stock and compare it with physical stock counts.
- Apply validation, approval and audit rules using PL/SQL.
- Monitor stock discrepancies and confirmed losses.
- Produce analytical reports for management.
- Present crop, stock, loss and reconciliation indicators through a Power BI dashboard connected to Oracle.

## 6. Data Source and Dataset Information

### 6.1 Primary agricultural reference dataset

**Publisher:** National Institute of Statistics of Rwanda (NISR)
**Dataset:** Season B: Crop Production
**Survey:** Rwanda Seasonal Agricultural Survey, 2023/2024 agricultural year
**Reference period:** Marchâ€“June 2024
**Geographic coverage:** Rwanda
**Records:** 35,584
**Columns:** 98
**CSV size:** 16,400,975 bytes (approximately 15.64 MiB)
**Format:** CSV, UTF-8

Dataset source:

https://data.gov.rw/datasets/eb96d559-71aa-430e-b00c-09da8fbeaf1a

NISR microdata catalogue:

https://www.microdata.statistics.gov.rw/index.php/catalog/113

Dataset documentation:

[`data/dataset_card.md`](data/dataset_card.md)

### 6.2 Data-use conditions

The NISR dataset page identifies the dataset as PUBLIC and provides usage conditions permitting use, sharing and adaptation with appropriate source attribution and without implying NISR endorsement.

The platform does not identify a specific named licence. Therefore, no unverified Creative Commons licence is claimed.

The dataset card documents the source, usage conditions, structure, limitations and quality observations.

### 6.3 Separation of data origins

The NISR dataset contains plot-level agricultural survey observations. It does not contain the complete cooperative warehouse transactions needed by HarvestLink.

Therefore:

- NISR observations are maintained as real agricultural survey/reference data.
- Cooperative receipts, stock movements, physical counts, losses and reconciliation demonstration records are maintained separately.
- Synthetic operational records are labelled `SYNTHETIC_TEST_DATA`.
- Synthetic transactions are not represented as real NISR observations or actual cooperative transactions.

## 7. Business Process

The cooperative business process was modelled using **diagrams.net (draw.io)**.

The process describes the movement of produce through receipt recording, stock monitoring, physical counting, reconciliation, loss investigation and reporting.

Files:

- [`docs/business_process/business_process_diagram.drawio`](docs/business_process/business_process_diagram.drawio)
- [`docs/business_process/business_process_diagram.drawio.pdf`](docs/business_process/business_process_diagram.drawio.pdf)
- [`docs/business_process/business_process_explanation.pdf`](docs/business_process/business_process_explanation.pdf)
- [Published business-process diagram link](docs/business_process/URL_for_BPMN_Design.txt)

## 8. Database Design

HarvestLink Rwanda uses Oracle Database 21c XE and a relational schema designed for cooperative inventory operations and agricultural survey/reference data.

The physical ERD documents **22 tables and 33 foreign-key relationships**.

Important database design deliverables:

- [`docs/design/erd.png`](docs/design/erd.png)
- [`docs/design/erd.svg`](docs/design/erd.svg)
- [`docs/design/normalization.md`](docs/design/normalization.md)
- [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md)

The design keeps NISR survey/reference data separate from operational cooperative records to preserve data provenance.

## 9. Database Environment

| Component | Configuration |
|---|---|
| Container database | XE |
| Pluggable database | `I_20252SEN163_JABO_HARVEST_DB` |
| Administrator | `JABO_ADMIN` |
| Data tablespace | `HARVEST_DATA` |
| Index tablespace | `HARVEST_IDX` |
| Temporary tablespace | `HARVEST_TEMP` |
| Database platform | Oracle Database 21c XE |

Database setup scripts are located in:

`database/setup/`

The setup scripts create and verify the PDB, configure the administrator, configure tablespaces and document the local ARCHIVELOG and recovery settings.

## 10. Project Implementation: Phases 0â€“VI

### Phase 0 â€” Research and Proposal

Defined the project problem, objectives, agricultural data source, preliminary requirements and the proposed Power BI analytics innovation.

Files:

- `docs/research/`
- `docs/proposal/`
- `docs/requirements/`

### Phase I â€” Business Process Modelling

Developed the cooperative operational business-process diagram and accompanying explanation.

Files:

- `docs/business_process/`

### Phase II â€” Data Quality and Database Design

Prepared the dataset card, data-quality assessment, normalization analysis, ERD and data dictionary.

Files:

- `data/dataset_card.md`
- `docs/design/`

### Phase III â€” Oracle Database Creation

Created the HarvestLink PDB, configured its administrator and tablespaces, and configured and verified the local database recovery settings.

Files:

- `database/setup/`
- `database/PHASE_III_README.md`

### Phase IV â€” Database Implementation and Data Loading

Implemented database tables, constraints, indexes and reporting views. Prepared staging and data-loading scripts, and created synthetic operational demonstration records.

Files:

- `database/ddl/`
- `database/dml/`
- `database/tests/`

### Phase V â€” Advanced PL/SQL Development and Analytics

Implemented database functions, procedures, a stock reconciliation package and analytical queries.

**Functions:**
- `FN_GET_STOCK_BALANCE`
- `FN_GET_RECEIPT_TOTAL`
- `FN_COOP_LOSS_TOTAL`
- `FN_CAN_POST_RECEIPT`

**Procedures:**
- `PR_POST_RECEIPT`
- `PR_RECORD_STOCK_TRANSFER`
- `PR_RECORD_COUNT_DETAIL`
- `PR_SUBMIT_STOCK_COUNT`
- `PR_CONFIRM_STOCK_LOSS`

**Package:**
- `PKG_STOCK_RECONCILIATION`

**Analytical scripts:**
- Crop ranking by received quantity.
- Comparison of daily receipts with the previous day.
- Latest receipt per crop.
- Cumulative received quantity.

Files:

- `plsql/functions/`
- `plsql/procedures/`
- `plsql/packages/`
- `plsql/analytics/`

### Phase VI â€” Advanced Programming and Auditing

Implemented date-based DML restrictions, public holiday checks, security auditing, simple triggers, a compound trigger, role-based permissions and SQL injection prevention tests.

The system protects the following operational tables:

- `PRODUCE_RECEIPT`
- `RECEIPT_DETAIL`
- `PHYSICAL_STOCK_COUNT`
- `COUNT_DETAIL`
- `STOCK_RECONCILIATION`
- `LOSS_RECORD`
- `STOCK_MOVEMENT`

**Security features:**
- `HOLIDAYS` table for public holiday records.
- `SECURITY_AUDIT_LOG` for allowed and denied operations.
- `FN_CHECK_DML_RESTRICTION` for date validation.
- `PR_LOG_SECURITY_ATTEMPT` for autonomous audit logging.
- `PR_ENFORCE_DML_RULE` for operation enforcement.
- Simple triggers for statement-level restrictions and auditing.
- Compound trigger for stock movement auditing.
- Employee, manager and auditor application roles.
- SQL injection prevention using bind variables.

Testing included weekday-denial, weekend-allowed and public-holiday-denial scenarios, audit persistence, access-control checks and TKPROF performance analysis.

Report:

[`docs/phase6_report.pdf`](docs/phase6_report.pdf)

## 11. Phase VII Innovation â€” Power BI Analytics Dashboard

HarvestLink Rwanda uses **Microsoft Power BI Desktop** as its interactive analytics innovation.

The dashboard connects to the project's actual Oracle PDB using a dedicated read-only database account.

**Power BI version:** 2.160.1233.0, 64-bit (November 2026)
**Connectivity mode:** Import
**Oracle account:** `HL_DASHBOARD`
**Database service:** `I_20252SEN163_JABO_HARVEST_DB`

### 11.1 Dashboard reporting views

Power BI reads the following approved Oracle views:

| View | Purpose |
|---|---|
| `VW_DASHBOARD_KPI` | Overall dashboard indicators |
| `VW_DASHBOARD_RECEIPT_TRENDS` | Daily produce-receipt trends |
| `VW_DASHBOARD_LOSS_SUMMARY` | Crop-level post-harvest losses |
| `VW_DASHBOARD_RECONCILIATION` | Physical versus recorded stock |

### 11.2 Dashboard features

- Total produce receipts.
- Total produce received in kilograms.
- Total post-harvest losses in kilograms.
- Total absolute stock variance in kilograms.
- Daily receipts by crop.
- Losses by crop.
- Physical stock versus recorded stock.

### 11.3 Current demonstration results

The following values represent the verified synthetic operational demonstration dataset:

| Indicator | Result |
|---|---:|
| Total receipts | 50 |
| Receipt lines | 50 |
| Produce received | 6,480 KG |
| Recorded loss quantity | 43 KG |
| Reconciliation detail lines | 75 |
| Net stock variance | 5 KG |
| Absolute stock variance | 185 KG |
| Discrepancy lines | 37 |

All three operational quantity categoriesâ€”receipts, losses and reconciliationâ€”were verified to use kilograms.

### 11.4 Dashboard security

The `HL_DASHBOARD` account is a separate read-only account.

It has:
- `CREATE SESSION`.
- `SELECT` access to the four approved dashboard views.
- No direct SELECT permission on operational base tables.
- No administrator role.
- No INSERT, UPDATE or DELETE privileges on operational tables.

The dashboard account's restricted access was tested in Oracle.

The dashboard displays aggregated reporting data. Business rules, validation, triggers and auditing remain enforced by the Oracle database and PL/SQL.

### 11.5 How to run the dashboard

1. Start the local Oracle Database 21c XE service.
2. Open the HarvestLink PDB and ensure it is READ WRITE.
3. Confirm that all four dashboard views are valid.
4. Open Microsoft Power BI Desktop.
5. Open `innovation/HarvestLink_Analytics_Dashboard.pbix`.
6. Use the Oracle data-source credentials for `HL_DASHBOARD` if prompted.
7. Select Refresh to import the current data from Oracle.

The report uses Import mode. Data is updated when the report is refreshed; it is not a real-time DirectQuery report.

Further documentation:

[`innovation/README.md`](innovation/README.md)

## 12. Data Pipeline

The HarvestLink data pipeline explains how agricultural source data and operational demonstration data move through the project's development and implementation stages.

The eight pipeline stages are:

1. Data source.
2. Data quality assessment and design.
3. Oracle database environment.
4. Data cleaning, staging and loading.
5. PL/SQL business logic and analytics.
6. Rules, security and auditing.
7. Power BI innovation.
8. Final analytical results.

Diagram:

[`docs/pipeline/data_pipeline.png`](docs/pipeline/data_pipeline.png)

Editable source:

[`docs/pipeline/data_pipeline.drawio`](docs/pipeline/data_pipeline.drawio)

## 13. Challenges Encountered

### Data quality

The NISR dataset contains missing cells, trailing whitespace and inconsistent category labels. These issues were documented in the dataset card and assessed before the later staging and loading work.

### Data source limitations

The public agricultural survey records plot-level production observations rather than the full operational activities of a cooperative warehouse. Synthetic operational records were therefore created separately for system testing and demonstration.

### Database design and implementation

Designing the relational structure, implementing constraints, loading data, and developing database procedures required iterative testing and corrections.

### PL/SQL security

Date-based restrictions, autonomous audit logging and role-based permissions required testing across different database accounts and transaction scenarios.

### Analytics integration

Connecting Power BI to Oracle required configuring the Oracle provider, setting up database credentials and creating a dedicated read-only account.

## 14. Future Improvements

- Pilot HarvestLink with authorized real cooperative operational data.
- Expand validation and approval workflows.
- Introduce automated data-loading and refresh processes.
- Add additional date, crop, cooperative and location filters.
- Expand management reports for stock losses and reconciliation.
- Add operational alerts and enhanced security monitoring.
- Evaluate a suitable deployed refresh architecture for authorized users.

## 15. Repository Structure

The repository is organized as follows:

```text
JABO_20252SEN163_Harvestlink/
â”‚
â”œâ”€â”€ README.md
â”‚
â”œâ”€â”€ data/
â”‚   â”œâ”€â”€ raw/
â”‚   â””â”€â”€ dataset_card.md
â”‚
â”œâ”€â”€ database/
â”‚   â”œâ”€â”€ setup/
â”‚   â”œâ”€â”€ ddl/
â”‚   â”œâ”€â”€ dml/
â”‚   â”œâ”€â”€ tests/
â”‚   â””â”€â”€ PHASE_III_README.md
â”‚
â”œâ”€â”€ docs/
â”‚   â”œâ”€â”€ research/
â”‚   â”œâ”€â”€ proposal/
â”‚   â”œâ”€â”€ requirements/
â”‚   â”œâ”€â”€ business_process/
â”‚   â”œâ”€â”€ design/
â”‚   â”œâ”€â”€ pipeline/
â”‚   â”œâ”€â”€ presentation/
â”‚   â””â”€â”€ phase6_report.pdf
â”‚
â”œâ”€â”€ plsql/
â”‚   â”œâ”€â”€ functions/
â”‚   â”œâ”€â”€ procedures/
â”‚   â”œâ”€â”€ packages/
â”‚   â”œâ”€â”€ analytics/
â”‚   â””â”€â”€ triggers/
â”‚
â”œâ”€â”€ queries/
â”‚
â”œâ”€â”€ tests/
â”‚
â”œâ”€â”€ trace/
â”‚
â”œâ”€â”€ innovation/
â”‚   â”œâ”€â”€ README.md
â”‚   â”œâ”€â”€ HarvestLink_Analytics_Dashboard.pbix
â”‚   â””â”€â”€ screenshots/
â”‚
â”œâ”€â”€ screenshots/
â”‚
â””â”€â”€ .gitignore
```

## 16. How to Set Up and Run the Project

### Prerequisites

- Oracle Database 21c XE.
- Access to the required Oracle administrative account.
- Oracle SQL Developer or Visual Studio Code with Oracle SQL Developer extension.
- Microsoft Power BI Desktop for the analytics dashboard.
- Git for version control.

### Step 1 â€” Create and configure the PDB

From `database/setup/`, review and execute the setup scripts in order:

1. `01_create_pdb.sql`
2. `02_create_user.sql`
3. `03_tablespaces.sql`
4. `04_archive_log.sql`
5. `05_verify.sql`

Important:
- Use the execution account and database container specified in each script header.
- The PDB administrator is created by the `ADMIN USER` clause in script 01.
- Replace credential placeholders locally before executing setup scripts.
- ARCHIVELOG is a CDB-wide setting. Script 04 is intended for a local XE installation and requires a full CDB restart. Do not execute it on a shared database server.
- If the PDB and tablespaces already exist, verify them instead of running the creation scripts again.

The database setup guide is in `database/PHASE_III_README.md`.

### Step 2 â€” Create the database schema

Connect to the HarvestLink PDB as `JABO_ADMIN`.

Execute the database DDL scripts in order:

1. `database/ddl/01_create_tables.sql`
2. `database/ddl/02_constraints.sql`
3. `database/ddl/03_indexes.sql`
4. `database/ddl/04_views.sql`

### Step 3 â€” Load and prepare data

Review and execute the DML scripts:

1. `database/dml/05_staging_load.sql`
2. `database/dml/06_clean.sql`
3. `database/dml/07_load_tables.sql`
4. `database/dml/11_synthetic_operational_data.sql`

Preserve the original NISR source files and keep synthetic operational records clearly labelled.

### Step 4 â€” Run the PL/SQL implementation

Review the scripts in:

- `plsql/functions/`
- `plsql/procedures/`
- `plsql/packages/`
- `plsql/analytics/`

Compile the package specification before its body. Confirm that the functions, procedures, package and analytical queries execute successfully.

Execute the dashboard view scripts in `plsql/analytics/`:

- `05_create_dashboard_views.sql`
- `06_refine_dashboard_kpis.sql`

Confirm that all four dashboard views are valid.

### Step 5 â€” Configure security and auditing

Review the Phase VI scripts in `plsql/triggers/`.

Recommended setup sequence for a new installation:

1. Create audit tables.
2. Create the date-restriction function.
3. Create the autonomous logging procedure.
4. Create the enforcement procedure.
5. Create the simple triggers.
6. Create the compound stock movement trigger.
7. Load the holiday records.
8. Create application roles.
9. Create test users.
10. Grant role permissions.
11. Assign roles to test users.
12. Run SQL injection prevention tests.
13. Apply the final enforcement procedure update with the optional test date.

Use the script comments to confirm the appropriate execution account and order. Passwords must be supplied locally and never committed to the repository.

### Step 6 â€” Run database tests

Review the test scripts in:

- `database/tests/`
- `tests/`
- `queries/`

Verify constraints, procedures, functions, triggers, audit records and user permissions.

### Step 7 â€” Inspect performance traces

The `trace/` folder contains the SQL Trace scripts, formatted TKPROF reports and transaction comparison.

### Step 8 â€” Connect Power BI

Follow the instructions in `innovation/README.md` to connect Microsoft Power BI Desktop to the HarvestLink PDB with the `HL_DASHBOARD` read-only account.

## 17. References

Benimana, G. U., Ritho, C., & Irungu, P. (2021). Assessment of factors affecting the decision of smallholder farmers to use alternative maize storage technologies in Gatsibo District-Rwanda. *Heliyon, 7*(10), e08235. https://doi.org/10.1016/j.heliyon.2021.e08235

Microsoft. (n.d.). *Oracle database connector*. Microsoft Learn. https://learn.microsoft.com/en-us/power-query/connectors/oracle-database

National Institute of Statistics of Rwanda. (2024). *Seasonal Agricultural Survey â€” Season B, 2024*. https://gis.statistics.gov.rw/statistical-publications/agriculture-environment/seasonal-agricultural-survey-season-b-2024

National Institute of Statistics of Rwanda. (2026). *Season B: Crop Production* [Dataset]. Data Sharing Platform. https://data.gov.rw/datasets/eb96d559-71aa-430e-b00c-09da8fbeaf1a

Oracle. (2024). *Oracle Database PL/SQL Language Reference (21c)*. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/index.html

Sheahan, M., & Barrett, C. B. (2017). Review: Food loss and waste in Sub-Saharan Africa. *Food Policy, 70*, 1â€“12. https://doi.org/10.1016/j.foodpol.2017.03.012

UGAMA. (n.d.). *Coops DMS â€” Cooperatives Digital Management and Monitoring System*. https://ugama.org.rw/cdms/

---

## 18. Project Completion

HarvestLink Rwanda brings together seven phases of research, design, Oracle database implementation, PL/SQL development, security, auditing, analytics and innovation.

The project demonstrates how an Oracle database can support cooperative stock reconciliation and post-harvest loss monitoring through structured data management, controlled business operations and interactive reporting.

**Student:** JABO Ghislain
**Student ID:** 20252SEN163
**Group:** I

*Excel with excellence!*
