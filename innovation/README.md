# HarvestLink Rwanda — Analytics Dashboard

## 1. Overview

The HarvestLink Analytics Dashboard is the Phase VII innovation for the HarvestLink Rwanda cooperative stock reconciliation and post-harvest loss monitoring system.

It is developed using Microsoft Power BI Desktop and connects to the project's Oracle Database 21c XE PDB.

The dashboard provides visual summaries of:
- Produce received.
- Daily receipt trends.
- Post-harvest losses.
- Physical stock versus recorded stock.
- Inventory discrepancy indicators.

**Important data note:** The current operational cooperative records are synthetic demonstration data. They are not actual cooperative transactions or NISR survey observations. The NISR Season B 2024 dataset is maintained separately.

## 2. Technology and Version

| Component | Technology |
|---|---|
| Database | Oracle Database 21c XE |
| Database programming | PL/SQL |
| Dashboard | Microsoft Power BI Desktop |
| Power BI version | 2.160.1233.0 (64-bit, November 2026) |
| Oracle connection | Oracle Database connector |
| Connectivity mode | Import |
| Data format | Oracle reporting views |
| Version control | Git and GitHub |

## 3. Project Database Connection

The dashboard connects to the following PDB:

- CDB: XE
- PDB: I_20252SEN163_JABO_HARVEST_DB
- Host: localhost
- Port: 1521
- Service name: I_20252SEN163_JABO_HARVEST_DB

The connection uses the dedicated Oracle account:

`HL_DASHBOARD`

The account is granted SELECT access only to the four approved dashboard views.

No administrator password or database connection secret should be stored in this folder or committed to GitHub.

## 4. Dashboard Data Sources

Power BI imports data from these Oracle views owned by JABO_ADMIN:

| Oracle view | Purpose |
|---|---|
| VW_DASHBOARD_KPI | Overall dashboard indicators |
| VW_DASHBOARD_RECEIPT_TRENDS | Daily produce receipt trends |
| VW_DASHBOARD_LOSS_SUMMARY | Crop-level post-harvest losses |
| VW_DASHBOARD_RECONCILIATION | Crop-level physical and recorded stock comparison |

The reporting views aggregate operational data and avoid exposing individual member names, staff names and investigation findings.

## 5. Dashboard Indicators

The demonstration dashboard includes the following verified results:

| Indicator | Demonstration result |
|---|---:|
| Total receipts | 50 |
| Total receipt lines | 50 |
| Produce received | 6,480 KG |
| Recorded loss quantity | 43 KG |
| Reconciliation detail lines | 75 |
| Net stock variance | 5 KG |
| Absolute stock variance | 185 KG |
| Discrepancy lines | 37 |

These figures describe the current synthetic demonstration records and may change when the underlying Oracle data changes.

All operational quantities used in these dashboard summaries were verified to use KG.

## 6. Dashboard Visualizations

The Power BI report contains:

1. Total produce receipts KPI card.
2. Total produce received KPI card.
3. Total post-harvest losses KPI card.
4. Total absolute stock variance KPI card.
5. Daily produce receipts by crop chart.
6. Post-harvest losses by crop chart.
7. Physical stock versus recorded stock chart.

The report includes a notice identifying the operational demonstration records as synthetic test data.

## 7. How to Connect and Run

### Prerequisites

- Oracle Database 21c XE running locally.
- HarvestLink PDB open in READ WRITE mode.
- The four dashboard reporting views created and valid.
- Oracle account HL_DASHBOARD created and granted SELECT on the four views.
- Microsoft Power BI Desktop installed.
- Oracle bundled provider enabled for Import mode.

### Connection steps

1. Open Microsoft Power BI Desktop.
2. Select Home, then Get Data, then More.
3. Select Database and choose Oracle Database.
4. Enter the server:

   `localhost:1521/I_20252SEN163_JABO_HARVEST_DB`

5. Select Import connectivity mode.
6. Choose Basic database authentication.
7. Enter username `HL_DASHBOARD`.
8. Enter the dashboard account password locally.
9. Set the privacy level to Organizational.
10. Connect to the JABO_ADMIN schema.
11. Select only the four VW_DASHBOARD views listed in Section 4.
12. Load the data.
13. Open the report and use Refresh to retrieve the latest data from Oracle.

### Open the existing report

Open:

`HarvestLink_Analytics_Dashboard.pbix`

The report is saved in this innovation folder.

### Data refresh behavior

The dashboard uses Import mode. It displays imported data and retrieves updated information when a refresh is performed.

It is not a real-time DirectQuery dashboard.

## 8. Security Measures

Security is enforced by Oracle rather than by the Power BI visuals.

The HL_DASHBOARD account:
- Has CREATE SESSION permission.
- Has SELECT permission on the four approved dashboard views.
- Has no direct SELECT permission on PRODUCE_RECEIPT.
- Does not require DBA privileges.
- Is not granted INSERT, UPDATE or DELETE permissions on operational tables.

The account's restricted access was tested using Oracle.

The reporting views provide aggregated information while the database retains responsibility for business rules, validation, triggers and auditing.

Power BI credentials are stored locally through the data-source credential settings and are not included in this repository.

## 9. Screenshots and Evidence

The screenshots folder contains:

- `01_powerbi_dashboard.png` — dashboard showing the KPI cards and charts.
- `02_dashboard_security_test.png` — Oracle dashboard account access-control test.

These screenshots complement the live Power BI report. They do not replace the requirement to demonstrate the dashboard connected to the actual PDB.

## 10. Limitations and Future Improvements

Current limitations:
- Operational cooperative records are synthetic demonstration data.
- The dashboard uses Import mode, requiring refresh to retrieve updated data.
- The dashboard does not yet represent a live deployment in a real cooperative.

Future improvements:
- Pilot the database with authorized real cooperative operational records.
- Introduce scheduled refresh in an appropriately configured environment.
- Add more filters for date ranges, crops and cooperatives.
- Expand loss and reconciliation reporting.
- Introduce additional management alerts and monitoring.

## 11. Project Information

**Project:** HarvestLink Rwanda  
**Student:** JABO Ghislain  
**Student ID:** 20252SEN163  
**Group:** I  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Institution:** Adventist University of Central Africa (AUCA)

**GitHub repository:**
https://github.com/jaboghislain5-blip/JABO_20252SEN163_Harvestlink
