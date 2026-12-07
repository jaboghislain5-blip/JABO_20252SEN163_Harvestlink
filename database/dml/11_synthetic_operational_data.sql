
-- ============================================================
-- Script: 11_synthetic_operational_data.sql
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda
-- Course: INSY 8311 - Database Development with PL/SQL
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- Purpose: Create clearly labelled synthetic operational data.
-- Data classification: SYNTHETIC_TEST_DATA
-- ============================================================

SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK;

PROMPT ================================================
PROMPT HARVESTLINK - SYNTHETIC OPERATIONAL DATA
PROMPT ================================================


-- ============================================================
-- PART 1: SAFETY CHECK
-- Prevent accidental duplicate or mixed test-data loading.
-- ============================================================

DECLARE
    v_existing NUMBER;
BEGIN
    SELECT
        (SELECT COUNT(*) FROM cooperative) +
        (SELECT COUNT(*) FROM cooperative_member) +
        (SELECT COUNT(*) FROM system_user) +
        (SELECT COUNT(*) FROM coop_crop) +
        (SELECT COUNT(*) FROM storage_location) +
        (SELECT COUNT(*) FROM produce_receipt) +
        (SELECT COUNT(*) FROM receipt_detail) +
        (SELECT COUNT(*) FROM stock_movement) +
        (SELECT COUNT(*) FROM physical_stock_count) +
        (SELECT COUNT(*) FROM count_detail) +
        (SELECT COUNT(*) FROM stock_reconciliation) +
        (SELECT COUNT(*) FROM loss_record) +
        (SELECT COUNT(*) FROM audit_log)
    INTO v_existing
    FROM dual;

    IF v_existing > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20101,
            'Operational tables are not empty. Loading stopped to prevent duplicates.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Safety check passed. Operational tables are empty.'
    );
END;
/


-- ============================================================
-- PART 2: CREATE ONE DEMONSTRATION COOPERATIVE
-- ============================================================

PROMPT Creating demonstration cooperative...

INSERT INTO cooperative (
    cooperative_code,
    cooperative_name,
    status
)
VALUES (
    'SYNTH-COOP-001',
    'SYNTHETIC_TEST_DATA - HarvestLink Demonstration Cooperative',
    'ACTIVE'
);


-- ============================================================
-- PART 3: CREATE FIVE COOPERATIVE MEMBERS
-- ============================================================

PROMPT Creating five synthetic members...

INSERT INTO cooperative_member (
    cooperative_id,
    member_code,
    member_name,
    contact_details,
    status
)
SELECT
    c.cooperative_id,
    'SYN-M-' || TO_CHAR(n, 'FM000'),
    'SYNTHETIC_TEST_DATA - Member ' || TO_CHAR(n, 'FM000'),
    'Synthetic demonstration contact',
    'ACTIVE'
FROM cooperative c
CROSS JOIN (
    SELECT LEVEL AS n
    FROM dual
    CONNECT BY LEVEL <= 5
) numbers
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 4: CREATE THREE SYSTEM USERS
-- ============================================================

PROMPT Creating synthetic system users...

INSERT INTO system_user (
    cooperative_id,
    username,
    display_name,
    role,
    is_active
)
SELECT
    c.cooperative_id,
    u.username,
    u.display_name,
    u.role,
    'Y'
FROM cooperative c
CROSS JOIN (
    SELECT
        'syn_receiving_01' AS username,
        'SYNTHETIC - Receiving Officer' AS display_name,
        'RECEIVING' AS role
    FROM dual

    UNION ALL

    SELECT
        'syn_inventory_01',
        'SYNTHETIC - Inventory Officer',
        'INVENTORY'
    FROM dual

    UNION ALL

    SELECT
        'syn_manager_01',
        'SYNTHETIC - Cooperative Manager',
        'MANAGEMENT'
    FROM dual
) u
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 5: CREATE FIVE COOPERATIVE CROPS
-- ============================================================

PROMPT Creating five synthetic crop catalogue entries...

INSERT INTO coop_crop (
    cooperative_id,
    crop_name,
    unit_of_measure,
    is_active
)
SELECT
    c.cooperative_id,
    x.crop_name,
    'KG',
    'Y'
FROM cooperative c
CROSS JOIN (
    SELECT 'SYNTHETIC Maize' AS crop_name FROM dual
    UNION ALL
    SELECT 'SYNTHETIC Beans' FROM dual
    UNION ALL
    SELECT 'SYNTHETIC Rice' FROM dual
    UNION ALL
    SELECT 'SYNTHETIC Soybean' FROM dual
    UNION ALL
    SELECT 'SYNTHETIC Irish Potatoes' FROM dual
) x
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 6: CREATE THREE STORAGE LOCATIONS
-- ============================================================

PROMPT Creating three synthetic storage locations...

INSERT INTO storage_location (
    cooperative_id,
    location_code,
    location_name,
    location_type,
    is_active
)
SELECT
    c.cooperative_id,
    x.location_code,
    x.location_name,
    x.location_type,
    'Y'
FROM cooperative c
CROSS JOIN (
    SELECT
        'SYN-L-001' AS location_code,
        'SYNTHETIC - Main Warehouse' AS location_name,
        'WAREHOUSE' AS location_type
    FROM dual

    UNION ALL

    SELECT
        'SYN-L-002',
        'SYNTHETIC - Secondary Store',
        'STORE'
    FROM dual

    UNION ALL

    SELECT
        'SYN-L-003',
        'SYNTHETIC - Drying Facility',
        'DRYING_AREA'
    FROM dual
) x
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 7: CREATE TEN PRODUCE RECEIPTS
-- ============================================================

PROMPT Creating ten synthetic produce receipts...

INSERT INTO produce_receipt (
    cooperative_id,
    member_id,
    receipt_number,
    received_at,
    received_by_user_id,
    receipt_status,
    inspection_notes
)
SELECT
    c.cooperative_id,

    (
        SELECT m.member_id
        FROM cooperative_member m
        WHERE m.cooperative_id = c.cooperative_id
          AND m.member_code =
              'SYN-M-' || TO_CHAR(
                  MOD(n.n - 1, 5) + 1,
                  'FM000'
              )
    ),

    'SYN-REC-' || TO_CHAR(n.n, 'FM000'),

    CAST(
        SYSTIMESTAMP - NUMTODSINTERVAL(n.n, 'DAY')
        AS TIMESTAMP
    ),

    (
        SELECT u.user_id
        FROM system_user u
        WHERE u.cooperative_id = c.cooperative_id
          AND u.username = 'syn_receiving_01'
    ),

    'POSTED',

    'SYNTHETIC_TEST_DATA - Demonstration receipt inspection'

FROM cooperative c
CROSS JOIN (
    SELECT LEVEL AS n
    FROM dual
    CONNECT BY LEVEL <= 10
) n
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 8: CREATE FIFTY RECEIPT DETAILS
-- Ten receipts, each containing five crop lines.
-- ============================================================

PROMPT Creating synthetic receipt details...

INSERT INTO receipt_detail (
    receipt_id,
    coop_crop_id,
    accepted_quantity,
    unit_of_measure,
    quality_note
)
SELECT
    r.receipt_id,
    cc.coop_crop_id,

    100 + MOD(
        ROW_NUMBER() OVER (
            ORDER BY r.receipt_id, cc.coop_crop_id
        ),
        7
    ) * 10,

    cc.unit_of_measure,

    'SYNTHETIC_TEST_DATA - Demonstration quality inspection'

FROM produce_receipt r
JOIN cooperative c
    ON c.cooperative_id = r.cooperative_id
JOIN coop_crop cc
    ON cc.cooperative_id = c.cooperative_id
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 9: CREATE FIFTY RECEIPT STOCK MOVEMENTS
-- Each receipt line creates an inbound stock movement.
-- ============================================================

PROMPT Creating synthetic receipt movements...

INSERT INTO stock_movement (
    coop_crop_id,
    from_location_id,
    to_location_id,
    movement_type,
    quantity,
    unit_of_measure,
    moved_at,
    recorded_by_user_id,
    receipt_detail_id,
    reference_note
)
SELECT
    rd.coop_crop_id,
    NULL,
    sl.location_id,
    'RECEIPT',
    rd.accepted_quantity,
    rd.unit_of_measure,
    r.received_at,
    u.user_id,
    rd.receipt_detail_id,
    'SYNTHETIC_TEST_DATA - Receipt stock movement'

FROM receipt_detail rd
JOIN produce_receipt r
    ON r.receipt_id = rd.receipt_id
JOIN cooperative c
    ON c.cooperative_id = r.cooperative_id
JOIN storage_location sl
    ON sl.cooperative_id = c.cooperative_id
   AND sl.location_code = 'SYN-L-001'
JOIN system_user u
    ON u.cooperative_id = c.cooperative_id
   AND u.username = 'syn_receiving_01'
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 10: CREATE FIVE TRANSFER MOVEMENTS
-- ============================================================

PROMPT Creating synthetic transfer movements...

INSERT INTO stock_movement (
    coop_crop_id,
    from_location_id,
    to_location_id,
    movement_type,
    quantity,
    unit_of_measure,
    moved_at,
    recorded_by_user_id,
    reference_note
)
SELECT
    cc.coop_crop_id,
    source_loc.location_id,
    destination_loc.location_id,
    'TRANSFER',
    10,
    cc.unit_of_measure,
    SYSTIMESTAMP,
    u.user_id,
    'SYNTHETIC_TEST_DATA - Demonstration stock transfer'

FROM coop_crop cc
JOIN cooperative c
    ON c.cooperative_id = cc.cooperative_id
JOIN storage_location source_loc
    ON source_loc.cooperative_id = c.cooperative_id
   AND source_loc.location_code = 'SYN-L-001'
JOIN storage_location destination_loc
    ON destination_loc.cooperative_id = c.cooperative_id
   AND destination_loc.location_code = 'SYN-L-002'
JOIN system_user u
    ON u.cooperative_id = c.cooperative_id
   AND u.username = 'syn_inventory_01'
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 11: CREATE FIVE ISSUE MOVEMENTS
-- ============================================================

PROMPT Creating synthetic issue movements...

INSERT INTO stock_movement (
    coop_crop_id,
    from_location_id,
    to_location_id,
    movement_type,
    quantity,
    unit_of_measure,
    moved_at,
    recorded_by_user_id,
    reference_note
)
SELECT
    cc.coop_crop_id,
    sl.location_id,
    NULL,
    'ISSUE',
    2,
    cc.unit_of_measure,
    SYSTIMESTAMP,
    u.user_id,
    'SYNTHETIC_TEST_DATA - Demonstration stock issue'

FROM coop_crop cc
JOIN cooperative c
    ON c.cooperative_id = cc.cooperative_id
JOIN storage_location sl
    ON sl.cooperative_id = c.cooperative_id
   AND sl.location_code = 'SYN-L-002'
JOIN system_user u
    ON u.cooperative_id = c.cooperative_id
   AND u.username = 'syn_inventory_01'
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 12: CREATE FIVE PHYSICAL STOCK COUNTS
-- ============================================================

PROMPT Creating five synthetic physical stock counts...

INSERT INTO physical_stock_count (
    cooperative_id,
    count_number,
    counted_at,
    count_status,
    created_by_user_id,
    reviewed_by_user_id
)
SELECT
    c.cooperative_id,

    'SYN-COUNT-' || TO_CHAR(n.n, 'FM000'),

    CAST(
        SYSTIMESTAMP - NUMTODSINTERVAL(n.n, 'HOUR')
        AS TIMESTAMP
    ),

    'REVIEWED',

    (
        SELECT u.user_id
        FROM system_user u
        WHERE u.cooperative_id = c.cooperative_id
          AND u.username = 'syn_inventory_01'
    ),

    (
        SELECT u.user_id
        FROM system_user u
        WHERE u.cooperative_id = c.cooperative_id
          AND u.username = 'syn_manager_01'
    )

FROM cooperative c
CROSS JOIN (
    SELECT LEVEL AS n
    FROM dual
    CONNECT BY LEVEL <= 5
) n
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 13: CREATE SEVENTY-FIVE COUNT DETAILS
-- Five counts x five crops x three locations.
-- ============================================================

PROMPT Creating synthetic count details...

INSERT INTO count_detail (
    count_id,
    location_id,
    coop_crop_id,
    counted_quantity,
    unit_of_measure
)
SELECT
    psc.count_id,
    sl.location_id,
    cc.coop_crop_id,

    100 + MOD(
        ROW_NUMBER() OVER (
            ORDER BY
                psc.count_id,
                sl.location_id,
                cc.coop_crop_id
        ),
        20
    ) * 5,

    cc.unit_of_measure

FROM physical_stock_count psc
JOIN cooperative c
    ON c.cooperative_id = psc.cooperative_id
JOIN storage_location sl
    ON sl.cooperative_id = c.cooperative_id
JOIN coop_crop cc
    ON cc.cooperative_id = c.cooperative_id
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 14: CREATE STOCK RECONCILIATIONS
-- One reconciliation for every count detail.
-- Some records deliberately contain discrepancies.
-- ============================================================

PROMPT Creating synthetic stock reconciliations...

INSERT INTO stock_reconciliation (
    count_detail_id,
    book_quantity_snapshot,
    discrepancy_status,
    investigation_status,
    investigation_findings,
    loss_confirmed,
    reviewed_by_user_id,
    reviewed_at
)
SELECT
    cd.count_detail_id,

    CASE
        WHEN MOD(cd.count_detail_id, 4) = 0
            THEN cd.counted_quantity + 5
        WHEN MOD(cd.count_detail_id, 4) = 1
            THEN cd.counted_quantity - 5
        ELSE cd.counted_quantity
    END,

    CASE
        WHEN MOD(cd.count_detail_id, 10) = 0
          OR MOD(cd.count_detail_id, 4) IN (0, 1)
            THEN 'DISCREPANCY_FOUND'
        ELSE 'NO_DISCREPANCY'
    END,

    CASE
        WHEN MOD(cd.count_detail_id, 10) = 0
            THEN 'CLOSED'
        WHEN MOD(cd.count_detail_id, 4) IN (0, 1)
            THEN 'INVESTIGATED'
        ELSE 'NOT_REQUIRED'
    END,

    'SYNTHETIC_TEST_DATA - Demonstration reconciliation investigation',

    CASE
        WHEN MOD(cd.count_detail_id, 10) = 0
            THEN 'Y'
        ELSE 'N'
    END,

    u.user_id,
    SYSTIMESTAMP

FROM count_detail cd
JOIN physical_stock_count psc
    ON psc.count_id = cd.count_id
JOIN cooperative c
    ON c.cooperative_id = psc.cooperative_id
JOIN system_user u
    ON u.cooperative_id = c.cooperative_id
   AND u.username = 'syn_manager_01'
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 15: CREATE CONFIRMED LOSS RECORDS
-- Losses are created only for reconciliations marked Y.
-- ============================================================

PROMPT Creating synthetic confirmed loss records...

INSERT INTO loss_record (
    reconciliation_id,
    loss_quantity,
    unit_of_measure,
    loss_reason,
    confirmed_at,
    confirmed_by_user_id,
    notes
)
SELECT
    sr.reconciliation_id,

    5 + MOD(sr.reconciliation_id, 4),

    cc.unit_of_measure,

    CASE MOD(sr.reconciliation_id, 3)
        WHEN 0 THEN 'Handling damage'
        WHEN 1 THEN 'Moisture exposure'
        ELSE 'Packaging damage'
    END,

    SYSTIMESTAMP,

    u.user_id,

    'SYNTHETIC_TEST_DATA - Demonstration confirmed loss'

FROM stock_reconciliation sr
JOIN count_detail cd
    ON cd.count_detail_id = sr.count_detail_id
JOIN coop_crop cc
    ON cc.coop_crop_id = cd.coop_crop_id
JOIN physical_stock_count psc
    ON psc.count_id = cd.count_id
JOIN cooperative c
    ON c.cooperative_id = psc.cooperative_id
JOIN system_user u
    ON u.cooperative_id = c.cooperative_id
   AND u.username = 'syn_manager_01'
WHERE c.cooperative_code = 'SYNTH-COOP-001'
  AND sr.loss_confirmed = 'Y';


-- ============================================================
-- PART 16: CREATE TWENTY-FIVE AUDIT EVENTS
-- ============================================================

PROMPT Creating synthetic audit events...

INSERT INTO audit_log (
    user_id,
    event_type,
    entity_name,
    record_key,
    event_at,
    old_value_summary,
    new_value_summary
)
SELECT
    u.user_id,

    CASE MOD(n.n, 4)
        WHEN 0 THEN 'CREATE'
        WHEN 1 THEN 'UPDATE'
        WHEN 2 THEN 'APPROVE'
        ELSE 'OTHER'
    END,

    CASE MOD(n.n, 3)
        WHEN 0 THEN 'PRODUCE_RECEIPT'
        WHEN 1 THEN 'STOCK_MOVEMENT'
        ELSE 'PHYSICAL_STOCK_COUNT'
    END,

    'SYNTH-RECORD-' || TO_CHAR(n.n, 'FM000'),

    SYSTIMESTAMP - NUMTODSINTERVAL(n.n, 'MINUTE'),

    'SYNTHETIC_TEST_DATA - Previous test state',

    'SYNTHETIC_TEST_DATA - Demonstration event'

FROM cooperative c
JOIN system_user u
    ON u.cooperative_id = c.cooperative_id
   AND u.username = 'syn_manager_01'
CROSS JOIN (
    SELECT LEVEL AS n
    FROM dual
    CONNECT BY LEVEL <= 25
) n
WHERE c.cooperative_code = 'SYNTH-COOP-001';


-- ============================================================
-- PART 17: COMMIT THE SYNTHETIC OPERATIONAL DATA
-- ============================================================

COMMIT;

PROMPT Synthetic operational data committed successfully.


-- ============================================================
-- PART 18: VERIFY ALL THIRTEEN OPERATIONAL TABLES
-- ============================================================

PROMPT ================================================
PROMPT SYNTHETIC OPERATIONAL RECORD COUNTS
PROMPT ================================================

SELECT 'COOPERATIVE' AS table_name, COUNT(*) AS total_records
FROM cooperative
WHERE cooperative_code = 'SYNTH-COOP-001'

UNION ALL
SELECT 'COOPERATIVE_MEMBER', COUNT(*)
FROM cooperative_member
WHERE member_code LIKE 'SYN-M-%'

UNION ALL
SELECT 'SYSTEM_USER', COUNT(*)
FROM system_user
WHERE username LIKE 'syn_%'

UNION ALL
SELECT 'COOP_CROP', COUNT(*)
FROM coop_crop
WHERE crop_name LIKE 'SYNTHETIC %'

UNION ALL
SELECT 'STORAGE_LOCATION', COUNT(*)
FROM storage_location
WHERE location_code LIKE 'SYN-L-%'

UNION ALL
SELECT 'PRODUCE_RECEIPT', COUNT(*)
FROM produce_receipt
WHERE receipt_number LIKE 'SYN-REC-%'

UNION ALL
SELECT 'RECEIPT_DETAIL', COUNT(*)
FROM receipt_detail
WHERE quality_note LIKE 'SYNTHETIC_TEST_DATA%'

UNION ALL
SELECT 'STOCK_MOVEMENT', COUNT(*)
FROM stock_movement
WHERE reference_note LIKE 'SYNTHETIC_TEST_DATA%'

UNION ALL
SELECT 'PHYSICAL_STOCK_COUNT', COUNT(*)
FROM physical_stock_count
WHERE count_number LIKE 'SYN-COUNT-%'

UNION ALL
SELECT 'COUNT_DETAIL', COUNT(*)
FROM count_detail cd
JOIN physical_stock_count pc
    ON pc.count_id = cd.count_id
WHERE pc.count_number LIKE 'SYN-COUNT-%'

UNION ALL
SELECT 'STOCK_RECONCILIATION', COUNT(*)
FROM stock_reconciliation sr
JOIN count_detail cd
    ON cd.count_detail_id = sr.count_detail_id
JOIN physical_stock_count pc
    ON pc.count_id = cd.count_id
WHERE pc.count_number LIKE 'SYN-COUNT-%'

UNION ALL
SELECT 'LOSS_RECORD', COUNT(*)
FROM loss_record lr
WHERE lr.notes LIKE 'SYNTHETIC_TEST_DATA%'

UNION ALL
SELECT 'AUDIT_LOG', COUNT(*)
FROM audit_log
WHERE new_value_summary LIKE 'SYNTHETIC_TEST_DATA%'

ORDER BY table_name;


-- ============================================================
-- PART 19: VERIFY THE FOUR REPORTING VIEWS
-- ============================================================

PROMPT ================================================
PROMPT REPORTING VIEW RECORD COUNTS
PROMPT ================================================

SELECT
    'VW_RECEIPT_DETAIL_REPORT' AS view_name,
    COUNT(*) AS total_records
FROM vw_receipt_detail_report

UNION ALL

SELECT
    'VW_DAILY_RECEIPT_SUMMARY',
    COUNT(*)
FROM vw_daily_receipt_summary

UNION ALL

SELECT
    'VW_LOSS_REGISTER_READONLY',
    COUNT(*)
FROM vw_loss_register_readonly

UNION ALL

SELECT
    'VW_STOCK_RECONCILIATION_DETAIL',
    COUNT(*)
FROM vw_stock_reconciliation_detail;


-- ============================================================
-- END OF SCRIPT
-- ============================================================

PROMPT ================================================
PROMPT SYNTHETIC OPERATIONAL DATA LOADING COMPLETED
PROMPT ================================================
