## Data Pipeline, Challenges and Future Work

### Data Pipeline

The HarvestLink Rwanda data pipeline begins with the NISR Season B 2024 Crop Production dataset, containing 35,584 agricultural observations and 98 columns. Cooperative operational demonstration records are maintained separately and clearly labelled as synthetic test data.

The raw data undergoes quality assessment, normalization, ERD development and data dictionary preparation before being loaded into the Oracle Database 21c XE project PDB. Phase IV handles staging, transformation and loading. Phase V implements PL/SQL business logic and analytical processing. Phase VI applies security rules, triggers and autonomous auditing. Finally, Microsoft Power BI connects to approved Oracle dashboard views through a read-only account to present inventory and reconciliation indicators.

The complete pipeline is illustrated in `docs/pipeline/data_pipeline.png`.

### Challenges

- **Data quality:** The NISR dataset contains missing values, trailing spaces and inconsistent category labels. These were documented and assessed during data preparation.
- **Data source limitations:** The NISR survey provides plot-level agricultural observations rather than complete cooperative warehouse transactions. Operational demonstration records were therefore maintained separately and labelled as synthetic.
- **Database complexity:** Designing relational tables, implementing PL/SQL procedures and resolving database errors required iterative testing.
- **Security:** Date restrictions, access control and independent audit logging required careful trigger design and testing.
- **Analytics integration:** Connecting Power BI to Oracle required configuring the Oracle provider, database credentials and read-only reporting permissions.

### Future Work

- Pilot HarvestLink with real agricultural cooperatives and verified operational records.
- Improve data validation and automate data-loading procedures.
- Expand dashboard filtering, reporting and refresh management.
- Introduce additional performance monitoring and operational alerts.
- Strengthen user management and security monitoring as the system grows.