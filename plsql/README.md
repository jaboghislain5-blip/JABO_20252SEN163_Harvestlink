
# HarvestLink Rwanda — Phase V: PL/SQL Development

**Student:** JABO Ghislain  
**Student ID:** 20252SEN163  
**Group:** I  
**Project:** HarvestLink Rwanda — Cooperative Stock Reconciliation and Post-Harvest Loss Monitoring System  
**Course:** INSY 8311 — Database Development with PL/SQL  
**PDB:** I_20252SEN163_JABO_HARVEST_DB

---

## 1. Phase V Overview

Phase V implements the business logic of HarvestLink Rwanda using Oracle PL/SQL and the database tables developed in Phase IV.

The main objective is to automate important cooperative operations, including produce receipt posting, stock transfers, physical stock counting, stock reconciliation, and post-harvest loss confirmation.

The implementation includes:

- Four standalone functions.
- Five standalone procedures.
- One PL/SQL package.
- One explicit cursor.
- BULK COLLECT and FORALL for bulk processing.
- Four analytic queries using SQL window functions.
- Exception handling and transaction control.
- Separate testing scripts for functions, procedures, and the package.

The operational demonstration records used for testing are synthetic records labelled SYNTHETIC_TEST_DATA. They are not NISR survey observations.

---

## 2. Design Questions

### Question 1: Which business problem does each procedure and function solve, and why should that logic live in the database rather than in the application?

The database stores the authoritative records for cooperative receipts, inventory movements, physical counts, reconciliations, and post-harvest losses.

Implementing business rules in PL/SQL ensures that different applications use the same validation rules and that related database operations can be controlled within one transaction.

### A. Standalone Functions

| Function | Business problem solved | Purpose |
|---|---|---|
| FN_GET_STOCK_BALANCE | Determines how much stock of a particular crop is available at a storage location. | Calculates stock using inbound and outbound stock movements. |
| FN_GET_RECEIPT_TOTAL | Determines the total quantity accepted under a produce receipt. | Calculates the sum of receipt-detail quantities. |
| FN_COOP_LOSS_TOTAL | Determines the total confirmed loss for a cooperative over a selected period and unit of measure. | Supports post-harvest loss monitoring. |
| FN_CAN_POST_RECEIPT | Determines whether a receipt is ready for posting. | Checks that a receipt exists, is in DRAFT status, and has at least one receipt-detail line. |

These functions live in the database because they calculate and validate information directly from the authoritative HarvestLink records. They can also be reused by different procedures and applications.

### B. Standalone Procedures

| Procedure | Business problem solved | Purpose |
|---|---|---|
| PR_POST_RECEIPT | How can accepted produce be added to inventory? | Validates and posts a draft receipt, creates inbound stock movements, and updates the receipt status. |
| PR_RECORD_STOCK_TRANSFER | How can produce be transferred between storage locations safely? | Checks available stock and records a transfer movement. |
| PR_RECORD_COUNT_DETAIL | How can an inventory officer record actual physical stock? | Validates and records physical stock quantities during a stock count. |
| PR_SUBMIT_STOCK_COUNT | How can a completed physical count be submitted? | Validates the stock count, updates its status, and creates an audit event. |
| PR_CONFIRM_STOCK_LOSS | How can an investigated stock shortage be officially confirmed? | Creates a loss record, closes the reconciliation, and records the action in the audit log. |

These procedures are implemented in the database because each operation changes related records that must remain consistent. Keeping the logic in PL/SQL also prevents different applications from applying different business rules.

### C. PL/SQL Package

The package is named:

`PKG_STOCK_RECONCILIATION`

Its public procedure is:

`PR_PROCESS_SUBMITTED_COUNTS`

It processes submitted physical stock counts that do not yet have reconciliation records.

The package contains two private helper subprograms:

- `FN_CLASSIFY_DISCREPANCY`: Determines whether the physical quantity differs from the calculated book quantity.
- `PR_WRITE_BATCH_AUDIT`: Records the results of a reconciliation batch in AUDIT_LOG.

The helper subprograms remain private because external users should call the main package procedure instead of invoking internal processing steps independently.

The package uses an explicit cursor, BULK COLLECT, and FORALL to process submitted count details in batches.

---

### Question 2: How will your code keep working if the data type or size of a column changes later?

The implementation uses the `%TYPE` attribute to declare parameters and variables based on existing database column definitions.

For example:

`p_receipt_id IN produce_receipt.receipt_id%TYPE`

This allows the parameter to inherit the data type of the corresponding database column rather than repeating the type and size manually.

When a column definition changes, dependent PL/SQL objects must be reviewed and recompiled. Compilation status can be checked using USER_OBJECTS and USER_ERRORS.

Using `%TYPE` reduces data-type mismatches but does not remove the need to review business logic when the meaning or allowed values of a column changes.

---

### Question 3: Which values in your code might change in the future, and how will you avoid writing them directly into the code?

Values that vary between business transactions are supplied through parameters or retrieved from the relevant database records.

Examples include:

- Cooperative IDs.
- Receipt IDs.
- Crop IDs.
- Storage location IDs.
- User IDs.
- Quantities and units of measure.
- Reporting-period dates.

For example, stock transfer and physical count procedures retrieve the unit of measure from COOP_CROP instead of assuming that every crop is measured in kilograms.

Status values such as DRAFT, POSTED, OPEN, SUBMITTED, and CLOSED follow the business rules and CHECK constraints established in Phase IV. If the allowed statuses change, the corresponding database constraints and PL/SQL logic must be updated together.

The package currently retrieves submitted count details in batches of 100 rows. This batch size can be adjusted after performance testing.

Synthetic identifiers are used only in testing and are not hardcoded into production business operations.

---

### Question 4: Which Oracle errors can each subprogram raise, and how will you turn them into messages a user can understand?

The implementation uses predefined Oracle exceptions, user-defined exceptions, and RAISE_APPLICATION_ERROR to return understandable messages.

Examples of handled conditions include:

| Error condition | User-facing explanation |
|---|---|
| Referenced crop or receipt does not exist. | The requested record does not exist. |
| Storage location is inactive. | The selected storage location cannot be used. |
| User is inactive. | Inactive users cannot perform this operation. |
| Cooperative ownership does not match. | The selected records must belong to the same cooperative. |
| Insufficient stock. | Available stock is less than the requested transfer quantity. |
| Invalid quantity. | The supplied quantity does not satisfy the business rules. |
| Receipt is not ready. | Only eligible draft receipts can be posted. |
| Stock count is already submitted. | Only OPEN stock counts can be submitted. |
| Loss has already been confirmed. | A loss cannot be confirmed more than once for the same reconciliation. |
| Investigation is incomplete. | A reconciliation must be investigated before confirming a loss. |

The subprograms use exception sections to handle expected errors and unexpected Oracle errors. Unexpected errors are returned with the name of the failing subprogram and the Oracle error message.

---

### Question 5: Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?

COMMIT should normally happen in the program or anonymous PL/SQL block that calls the business procedure.

The calling program should be responsible for deciding when the complete business operation has succeeded and when its changes should become permanent.

The procedures and package procedure use SAVEPOINT and ROLLBACK TO SAVEPOINT to undo their own work when an operation fails.

This approach prevents partial changes from remaining in the database.

For example, when confirming a stock loss, creating the LOSS_RECORD, updating STOCK_RECONCILIATION, and creating the audit entry must succeed or fail together.

The procedures do not issue COMMIT internally.

Testing scripts also use savepoints and roll back temporary test records after verification.

---

### Question 6: What does each window-function result tell you about your business, and what decision could someone make from it?

Four analytic queries were developed in the plsql/analytics/ directory.

**1. RANK — Rank crops by received quantity**

File: `01_rank_crops_by_received_quantity.sql`

Business question: Which crops contribute the highest quantities of produce received by each cooperative?

The query ranks crops according to their total accepted receipt quantities.

Business value: Cooperative managers can identify high-volume crops and make better storage and handling decisions.

**2. LAG — Compare daily receipts with the previous recorded day**

File: `02_compare_daily_receipts_with_previous_day.sql`

Business question: Is the quantity of a particular crop increasing or decreasing compared with its previous recorded receipt day?

The query uses LAG to retrieve the previous recorded quantity for the same crop and cooperative.

Business value: Managers can monitor changes in incoming supply and investigate increases or decreases.

The comparison is between consecutive recorded receipt days, which are not necessarily consecutive calendar days.

**3. ROW_NUMBER — Find the latest receipt per crop**

File: `03_latest_receipt_per_crop.sql`

Business question: What is the most recent receipt recorded for each crop?

The query uses ROW_NUMBER to identify the latest receipt within each cooperative and crop group.

Business value: Managers can quickly identify the latest supply received for each crop.

**4. SUM OVER — Calculate cumulative received quantities**

File: `04_cumulative_received_quantity.sql`

Business question: How much produce has each cooperative received cumulatively for every crop over time?

The query uses SUM with an analytic window to calculate running totals.

Business value: Managers can monitor cumulative supply and plan storage capacity and inventory requirements.

---

### Question 7: How will you prove that every object you created compiled without errors?

Every standalone function, procedure, package specification, and package body is compiled in Oracle.

After compiling each object, SHOW ERRORS is used to check for compilation errors.

The final verification query uses USER_OBJECTS to inspect the status of all expected PL/SQL objects.

A status of VALID indicates that the stored object compiled successfully.

USER_ERRORS can also be queried to display compilation errors when they exist.

The final verification returned 11 rows, and every object had status VALID in the project PDB:

`I_20252SEN163_JABO_HARVEST_DB`

The four analytic SQL queries are also executed separately to verify that they run successfully.

---

### Question 8: What naming convention will you use for procedures, functions, packages, cursors, exceptions, parameters, and variables, and why does a convention matter?

HarvestLink uses consistent naming conventions to make PL/SQL code easier to read, understand, maintain, and debug.

| Object or identifier | Naming convention | Example |
|---|---|---|
| Functions | FN_ | FN_GET_STOCK_BALANCE |
| Procedures | PR_ | PR_POST_RECEIPT |
| Packages | PKG_ | PKG_STOCK_RECONCILIATION |
| Cursors | C_ | C_PENDING_DETAILS |
| Exceptions | E_ | E_INSUFFICIENT_STOCK |
| Parameters | P_ | P_RECEIPT_ID |
| Local variables | V_ | V_SOURCE_BALANCE |
| Collection types | T_ | T_COUNT_DETAIL_ID_TAB |

SQL file names use lowercase snake_case and are numbered according to execution order.

Consistent naming makes the purpose of each identifier clear and reduces confusion between different PL/SQL objects.

---

## 3. Explicit Cursor and Bulk Processing

The package `PKG_STOCK_RECONCILIATION` contains the explicit cursor `C_PENDING_DETAILS`.

The cursor selects count-detail records belonging to submitted physical stock counts for a selected cooperative. It excludes records that already have stock reconciliation entries.

For each selected record, the cursor retrieves:

- Count detail ID.
- Physical counted quantity.
- Calculated book quantity.

The package uses `BULK COLLECT ... LIMIT 100` to retrieve records in batches of up to 100 rows.

It then uses `FORALL` to insert the reconciliation records in bulk.

The package compares the physical quantity with the calculated book quantity.

If both quantities are equal, the record is classified as `NO_DISCREPANCY`, and investigation is marked `NOT_REQUIRED`.

If the quantities differ, the record is classified as `DISCREPANCY_FOUND`, and investigation is marked `PENDING`.

The package also writes an audit event for a non-empty processing batch.

This approach reduces repeated SQL-to-PL/SQL context switching compared with processing each row through an individual INSERT statement.

---

## 4. Exception Handling and Transaction Management

The functions, procedures, and package include exception handling for expected business-rule violations and unexpected Oracle errors.

Data-changing procedures establish savepoints before performing their business operations.

When an error occurs, the affected transaction work is rolled back to the savepoint.

The package also rolls back its work when processing fails.

No COMMIT is issued inside the business procedures or package. The calling program controls the final transaction.

Audit records are inserted in the same transaction as the business operation they describe.

---

## 5. Phase V Object Inventory

### A. Functions

1. `plsql/functions/01_fn_get_stock_balance.sql`
2. `plsql/functions/02_fn_get_receipt_total.sql`
3. `plsql/functions/03_fn_coop_loss_total.sql`
4. `plsql/functions/04_fn_can_post_receipt.sql`

### B. Procedures

1. `plsql/procedures/01_pr_post_receipt.sql`
2. `plsql/procedures/02_pr_record_stock_transfer.sql`
3. `plsql/procedures/03_pr_record_count_detail.sql`
4. `plsql/procedures/04_pr_submit_stock_count.sql`
5. `plsql/procedures/05_pr_confirm_stock_loss.sql`

### C. Package

1. `plsql/packages/01_pkg_stock_reconciliation_spec.sql`
2. `plsql/packages/02_pkg_stock_reconciliation_body.sql`

### D. Analytics

1. `plsql/analytics/01_rank_crops_by_received_quantity.sql`
2. `plsql/analytics/02_compare_daily_receipts_with_previous_day.sql`
3. `plsql/analytics/03_latest_receipt_per_crop.sql`
4. `plsql/analytics/04_cumulative_received_quantity.sql`

### E. Tests

1. `tests/01_test_functions.sql`
2. `tests/02_test_procedures.sql`
3. `tests/03_test_stock_reconciliation_package.sql`

---

## 6. Testing Approach and Results

The tests are performed in the project's Oracle PDB.

Each test script displays the active PDB and records its expected and actual results through PASS and FAIL messages.

The tests cover normal inputs, edge cases, invalid inputs, duplicate operations, and transaction rollback.

### A. Function Testing

Test file: `tests/01_test_functions.sql`

The four standalone functions were tested for:

- Valid stock balance calculations.
- Locations with no stock movements.
- Valid receipt totals.
- Receipts without detail rows.
- Confirmed losses by unit and date period.
- Invalid date periods.
- Eligible and ineligible receipt posting.
- Invalid identifiers.

**Recorded result:**

- PASS: 14
- FAIL: 0

### B. Procedure Testing

Test file: `tests/02_test_procedures.sql`

All five standalone procedures were tested for successful business operations, invalid inputs, boundary conditions, and rollback behaviour.

The tests include:

- Produce receipt posting and inbound stock movement creation.
- Successful stock transfers and insufficient-stock rejection.
- Count quantity rounding, zero quantity, and negative quantity rejection.
- Physical stock count submission and audit logging.
- Successful loss confirmation, excessive loss rejection, and duplicate confirmation rejection.

An exception-order issue was identified in the duplicate loss-confirmation test and corrected. The test script was executed again after the correction.

**Final recorded result:**

- PASS: 27
- FAIL: 0

All temporary procedure test records were rolled back.

### C. Package Testing

Test file: `tests/03_test_stock_reconciliation_package.sql`

The package was tested for:

- Processing submitted count details.
- Correct discrepancy classification.
- Batch audit event creation.
- Skipping already processed records during a second run.
- Removal of temporary stock count records.
- Removal of temporary reconciliation records.
- Rollback of temporary audit events.

**Recorded result:**

- PASS: 14
- FAIL: 0

All temporary package test records were rolled back.

### D. Final Compilation Verification

The final compilation verification queried USER_OBJECTS for the four functions, five procedures, package specification, and package body.

**Final result: 11 rows selected. All 11 objects had status VALID.**

The active PDB was:

`I_20252SEN163_JABO_HARVEST_DB`

---

## 7. Data Provenance

HarvestLink maintains a distinction between NISR survey data and cooperative operational transactions.

The NISR survey tables contain the processed source survey observations.

The cooperative operational tables contain receipt, stock movement, physical stock count, reconciliation, and loss records.

All Phase V workflow tests use synthetic cooperative records labelled `SYNTHETIC_TEST_DATA`.

Synthetic demonstration records are not presented as genuine NISR observations.

---

## 8. Conclusion

Phase V implements the core PL/SQL business logic of HarvestLink Rwanda.

The four standalone functions provide stock calculations, receipt calculations, loss monitoring, and receipt validation.

The five standalone procedures support receipt posting, stock transfers, physical stock counting, count submission, and post-harvest loss confirmation.

The package automates stock reconciliation through an explicit cursor, BULK COLLECT, and FORALL.

Four analytic queries provide crop ranking, receipt comparison, latest receipt identification, and cumulative quantity analysis.

The recorded function, procedure, and package tests passed, and all eleven stored PL/SQL objects were confirmed VALID in the project PDB.

The next step is to complete the final evidence collection and publish the Phase V deliverables in the HarvestLink Rwanda GitHub repository.
