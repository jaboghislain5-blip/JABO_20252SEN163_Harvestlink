-- ============================================================
-- Script: 02_constraints.sql
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda
-- Course: INSY 8311 - Database Development with PL/SQL
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- Purpose: Add PK, FK, UNIQUE and CHECK constraints.
-- ============================================================

SET DEFINE OFF;

PROMPT Adding PRIMARY KEY constraints...

-- ============================================================
-- PART 1: PRIMARY KEY CONSTRAINTS
-- ============================================================

ALTER TABLE province
ADD CONSTRAINT pk_province
PRIMARY KEY (province_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE cooperative
ADD CONSTRAINT pk_cooperative
PRIMARY KEY (cooperative_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE crop_category
ADD CONSTRAINT pk_crop_category
PRIMARY KEY (category_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE district
ADD CONSTRAINT pk_district
PRIMARY KEY (district_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE survey_segment
ADD CONSTRAINT pk_survey_segment
PRIMARY KEY (segment_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE cooperative_member
ADD CONSTRAINT pk_cooperative_member
PRIMARY KEY (member_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE system_user
ADD CONSTRAINT pk_system_user
PRIMARY KEY (user_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE crop
ADD CONSTRAINT pk_crop
PRIMARY KEY (crop_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE survey_farmer
ADD CONSTRAINT pk_survey_farmer
PRIMARY KEY (segment_id, farmer_local_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE coop_crop
ADD CONSTRAINT pk_coop_crop
PRIMARY KEY (coop_crop_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE storage_location
ADD CONSTRAINT pk_storage_location
PRIMARY KEY (location_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE plot
ADD CONSTRAINT pk_plot
PRIMARY KEY (segment_id, farmer_local_id, plot_no)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE produce_receipt
ADD CONSTRAINT pk_produce_receipt
PRIMARY KEY (receipt_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE plot_crop_observation
ADD CONSTRAINT pk_plot_crop_observation
PRIMARY KEY (source_observation_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE physical_stock_count
ADD CONSTRAINT pk_physical_stock_count
PRIMARY KEY (count_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE receipt_detail
ADD CONSTRAINT pk_receipt_detail
PRIMARY KEY (receipt_detail_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE stock_movement
ADD CONSTRAINT pk_stock_movement
PRIMARY KEY (movement_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE count_detail
ADD CONSTRAINT pk_count_detail
PRIMARY KEY (count_detail_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE plot_crop_explanation
ADD CONSTRAINT pk_plot_crop_explanation
PRIMARY KEY (source_observation_id, sequence_no)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE stock_reconciliation
ADD CONSTRAINT pk_stock_reconciliation
PRIMARY KEY (reconciliation_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE loss_record
ADD CONSTRAINT pk_loss_record
PRIMARY KEY (loss_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE audit_log
ADD CONSTRAINT pk_audit_log
PRIMARY KEY (audit_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;


-- ============================================================
-- PART 2: FOREIGN KEY CONSTRAINTS
-- Oracle's default delete behaviour is NO ACTION.
-- ============================================================

PROMPT Adding FOREIGN KEY constraints...

-- NISR SURVEY / REFERENCE MODEL

ALTER TABLE district
ADD CONSTRAINT fk_district_province
FOREIGN KEY (province_id)
REFERENCES province (province_id)
ENABLE VALIDATE;

ALTER TABLE survey_segment
ADD CONSTRAINT fk_survey_segment_district
FOREIGN KEY (district_id)
REFERENCES district (district_id)
ENABLE VALIDATE;

ALTER TABLE survey_farmer
ADD CONSTRAINT fk_survey_farmer_survey_segment
FOREIGN KEY (segment_id)
REFERENCES survey_segment (segment_id)
ENABLE VALIDATE;

ALTER TABLE plot
ADD CONSTRAINT fk_plot_survey_farmer
FOREIGN KEY (segment_id, farmer_local_id)
REFERENCES survey_farmer (segment_id, farmer_local_id)
ENABLE VALIDATE;

ALTER TABLE crop
ADD CONSTRAINT fk_crop_category
FOREIGN KEY (category_id)
REFERENCES crop_category (category_id)
ENABLE VALIDATE;

ALTER TABLE plot_crop_observation
ADD CONSTRAINT fk_plot_crop_observation_plot
FOREIGN KEY (segment_id, farmer_local_id, plot_no)
REFERENCES plot (segment_id, farmer_local_id, plot_no)
ENABLE VALIDATE;

ALTER TABLE plot_crop_observation
ADD CONSTRAINT fk_plot_crop_observation_crop
FOREIGN KEY (crop_id)
REFERENCES crop (crop_id)
ENABLE VALIDATE;

ALTER TABLE plot_crop_explanation
ADD CONSTRAINT fk_plot_crop_explanation_observation
FOREIGN KEY (source_observation_id)
REFERENCES plot_crop_observation (source_observation_id)
ON DELETE CASCADE
ENABLE VALIDATE;


-- COOPERATIVE OPERATIONAL MODEL

ALTER TABLE cooperative_member
ADD CONSTRAINT fk_cooperative_member_cooperative
FOREIGN KEY (cooperative_id)
REFERENCES cooperative (cooperative_id)
ENABLE VALIDATE;

ALTER TABLE system_user
ADD CONSTRAINT fk_system_user_cooperative
FOREIGN KEY (cooperative_id)
REFERENCES cooperative (cooperative_id)
ENABLE VALIDATE;

ALTER TABLE coop_crop
ADD CONSTRAINT fk_coop_crop_cooperative
FOREIGN KEY (cooperative_id)
REFERENCES cooperative (cooperative_id)
ENABLE VALIDATE;

ALTER TABLE storage_location
ADD CONSTRAINT fk_storage_location_cooperative
FOREIGN KEY (cooperative_id)
REFERENCES cooperative (cooperative_id)
ENABLE VALIDATE;

ALTER TABLE produce_receipt
ADD CONSTRAINT fk_produce_receipt_cooperative
FOREIGN KEY (cooperative_id)
REFERENCES cooperative (cooperative_id)
ENABLE VALIDATE;

ALTER TABLE produce_receipt
ADD CONSTRAINT fk_produce_receipt_cooperative_member
FOREIGN KEY (member_id)
REFERENCES cooperative_member (member_id)
ENABLE VALIDATE;

ALTER TABLE produce_receipt
ADD CONSTRAINT fk_produce_receipt_system_user
FOREIGN KEY (received_by_user_id)
REFERENCES system_user (user_id)
ENABLE VALIDATE;

ALTER TABLE receipt_detail
ADD CONSTRAINT fk_receipt_detail_produce_receipt
FOREIGN KEY (receipt_id)
REFERENCES produce_receipt (receipt_id)
ON DELETE CASCADE
ENABLE VALIDATE;

ALTER TABLE receipt_detail
ADD CONSTRAINT fk_receipt_detail_coop_crop
FOREIGN KEY (coop_crop_id)
REFERENCES coop_crop (coop_crop_id)
ENABLE VALIDATE;

ALTER TABLE stock_movement
ADD CONSTRAINT fk_stock_movement_coop_crop
FOREIGN KEY (coop_crop_id)
REFERENCES coop_crop (coop_crop_id)
ENABLE VALIDATE;

ALTER TABLE stock_movement
ADD CONSTRAINT fk_stock_movement_from_location
FOREIGN KEY (from_location_id)
REFERENCES storage_location (location_id)
ENABLE VALIDATE;

ALTER TABLE stock_movement
ADD CONSTRAINT fk_stock_movement_to_location
FOREIGN KEY (to_location_id)
REFERENCES storage_location (location_id)
ENABLE VALIDATE;

ALTER TABLE stock_movement
ADD CONSTRAINT fk_stock_movement_recorded_by_user
FOREIGN KEY (recorded_by_user_id)
REFERENCES system_user (user_id)
ENABLE VALIDATE;

ALTER TABLE stock_movement
ADD CONSTRAINT fk_stock_movement_receipt_detail
FOREIGN KEY (receipt_detail_id)
REFERENCES receipt_detail (receipt_detail_id)
ON DELETE SET NULL
ENABLE VALIDATE;

ALTER TABLE physical_stock_count
ADD CONSTRAINT fk_physical_stock_count_cooperative
FOREIGN KEY (cooperative_id)
REFERENCES cooperative (cooperative_id)
ENABLE VALIDATE;

ALTER TABLE physical_stock_count
ADD CONSTRAINT fk_physical_stock_count_created_by_user
FOREIGN KEY (created_by_user_id)
REFERENCES system_user (user_id)
ENABLE VALIDATE;

ALTER TABLE physical_stock_count
ADD CONSTRAINT fk_physical_stock_count_reviewed_by_user
FOREIGN KEY (reviewed_by_user_id)
REFERENCES system_user (user_id)
ON DELETE SET NULL
ENABLE VALIDATE;

ALTER TABLE count_detail
ADD CONSTRAINT fk_count_detail_physical_stock_count
FOREIGN KEY (count_id)
REFERENCES physical_stock_count (count_id)
ON DELETE CASCADE
ENABLE VALIDATE;

ALTER TABLE count_detail
ADD CONSTRAINT fk_count_detail_storage_location
FOREIGN KEY (location_id)
REFERENCES storage_location (location_id)
ENABLE VALIDATE;

ALTER TABLE count_detail
ADD CONSTRAINT fk_count_detail_coop_crop
FOREIGN KEY (coop_crop_id)
REFERENCES coop_crop (coop_crop_id)
ENABLE VALIDATE;

ALTER TABLE stock_reconciliation
ADD CONSTRAINT fk_stock_reconciliation_count_detail
FOREIGN KEY (count_detail_id)
REFERENCES count_detail (count_detail_id)
ENABLE VALIDATE;

ALTER TABLE stock_reconciliation
ADD CONSTRAINT fk_stock_reconciliation_reviewed_by_user
FOREIGN KEY (reviewed_by_user_id)
REFERENCES system_user (user_id)
ON DELETE SET NULL
ENABLE VALIDATE;

ALTER TABLE loss_record
ADD CONSTRAINT fk_loss_record_stock_reconciliation
FOREIGN KEY (reconciliation_id)
REFERENCES stock_reconciliation (reconciliation_id)
ENABLE VALIDATE;

ALTER TABLE loss_record
ADD CONSTRAINT fk_loss_record_confirmed_by_user
FOREIGN KEY (confirmed_by_user_id)
REFERENCES system_user (user_id)
ENABLE VALIDATE;

ALTER TABLE audit_log
ADD CONSTRAINT fk_audit_log_system_user
FOREIGN KEY (user_id)
REFERENCES system_user (user_id)
ENABLE VALIDATE;


-- ============================================================
-- PART 3: UNIQUE CONSTRAINTS
-- ============================================================

PROMPT Adding UNIQUE constraints...

ALTER TABLE province
ADD CONSTRAINT uq_province_name
UNIQUE (province_name)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE district
ADD CONSTRAINT uq_district_province_label
UNIQUE (province_id, source_district_label)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE crop_category
ADD CONSTRAINT uq_crop_category_name
UNIQUE (category_name)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE crop
ADD CONSTRAINT uq_crop_source_name
UNIQUE (source_crop_name)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE cooperative
ADD CONSTRAINT uq_cooperative_code
UNIQUE (cooperative_code)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE cooperative_member
ADD CONSTRAINT uq_cooperative_member_code
UNIQUE (cooperative_id, member_code)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE coop_crop
ADD CONSTRAINT uq_coop_crop_name
UNIQUE (cooperative_id, crop_name)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE storage_location
ADD CONSTRAINT uq_storage_location_code
UNIQUE (cooperative_id, location_code)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE produce_receipt
ADD CONSTRAINT uq_produce_receipt_number
UNIQUE (cooperative_id, receipt_number)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE physical_stock_count
ADD CONSTRAINT uq_physical_stock_count_number
UNIQUE (cooperative_id, count_number)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE count_detail
ADD CONSTRAINT uq_count_detail_line
UNIQUE (count_id, location_id, coop_crop_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;

ALTER TABLE stock_reconciliation
ADD CONSTRAINT uq_stock_reconciliation_count_detail
UNIQUE (count_detail_id)
USING INDEX TABLESPACE harvest_idx
ENABLE VALIDATE;


-- ============================================================
-- PART 4: CHECK CONSTRAINTS
-- ============================================================

PROMPT Adding CHECK constraints...

ALTER TABLE plot
ADD CONSTRAINT ck_plot_area_sqm
CHECK (plot_area_sqm >= 0)
ENABLE VALIDATE;

ALTER TABLE plot_crop_explanation
ADD CONSTRAINT ck_explanation_sequence_no
CHECK (sequence_no IN (1, 2, 3))
ENABLE VALIDATE;

ALTER TABLE cooperative
ADD CONSTRAINT ck_cooperative_status
CHECK (status IN ('ACTIVE', 'INACTIVE'))
ENABLE VALIDATE;

ALTER TABLE cooperative_member
ADD CONSTRAINT ck_member_status
CHECK (status IN ('ACTIVE', 'INACTIVE'))
ENABLE VALIDATE;

ALTER TABLE system_user
ADD CONSTRAINT ck_system_user_role
CHECK (role IN ('RECEIVING', 'INVENTORY', 'MANAGEMENT'))
ENABLE VALIDATE;

ALTER TABLE system_user
ADD CONSTRAINT ck_system_user_active
CHECK (is_active IN ('Y', 'N'))
ENABLE VALIDATE;

ALTER TABLE coop_crop
ADD CONSTRAINT ck_coop_crop_active
CHECK (is_active IN ('Y', 'N'))
ENABLE VALIDATE;

ALTER TABLE storage_location
ADD CONSTRAINT ck_storage_location_active
CHECK (is_active IN ('Y', 'N'))
ENABLE VALIDATE;

ALTER TABLE storage_location
ADD CONSTRAINT ck_storage_location_type
CHECK (location_type IN ('WAREHOUSE', 'STORE', 'DRYING_AREA', 'OTHER'))
ENABLE VALIDATE;

ALTER TABLE produce_receipt
ADD CONSTRAINT ck_receipt_status
CHECK (receipt_status IN ('DRAFT', 'ACCEPTED', 'REJECTED', 'POSTED'))
ENABLE VALIDATE;

ALTER TABLE receipt_detail
ADD CONSTRAINT ck_receipt_detail_quantity
CHECK (accepted_quantity > 0)
ENABLE VALIDATE;

ALTER TABLE stock_movement
ADD CONSTRAINT ck_stock_movement_type
CHECK (movement_type IN ('RECEIPT', 'TRANSFER', 'ISSUE', 'ADJUSTMENT'))
ENABLE VALIDATE;

ALTER TABLE stock_movement
ADD CONSTRAINT ck_stock_movement_quantity
CHECK (quantity > 0)
ENABLE VALIDATE;

ALTER TABLE stock_movement
ADD CONSTRAINT ck_stock_movement_locations
CHECK (
       (movement_type = 'RECEIPT'
        AND from_location_id IS NULL
        AND to_location_id IS NOT NULL)

    OR (movement_type = 'TRANSFER'
        AND from_location_id IS NOT NULL
        AND to_location_id IS NOT NULL
        AND from_location_id <> to_location_id)

    OR (movement_type = 'ISSUE'
        AND from_location_id IS NOT NULL
        AND to_location_id IS NULL)

    OR (movement_type = 'ADJUSTMENT'
        AND (
               (from_location_id IS NULL AND to_location_id IS NOT NULL)
            OR (from_location_id IS NOT NULL AND to_location_id IS NULL)
        ))
)
ENABLE VALIDATE;

ALTER TABLE physical_stock_count
ADD CONSTRAINT ck_count_status
CHECK (count_status IN ('OPEN', 'SUBMITTED', 'REVIEWED', 'CLOSED'))
ENABLE VALIDATE;

ALTER TABLE count_detail
ADD CONSTRAINT ck_count_detail_quantity
CHECK (counted_quantity >= 0)
ENABLE VALIDATE;

ALTER TABLE stock_reconciliation
ADD CONSTRAINT ck_book_quantity_snapshot
CHECK (book_quantity_snapshot >= 0)
ENABLE VALIDATE;

ALTER TABLE stock_reconciliation
ADD CONSTRAINT ck_discrepancy_status
CHECK (discrepancy_status IN ('NO_DISCREPANCY', 'DISCREPANCY_FOUND'))
ENABLE VALIDATE;

ALTER TABLE stock_reconciliation
ADD CONSTRAINT ck_investigation_status
CHECK (investigation_status IN ('NOT_REQUIRED', 'PENDING', 'INVESTIGATED', 'CLOSED'))
ENABLE VALIDATE;

ALTER TABLE stock_reconciliation
ADD CONSTRAINT ck_loss_confirmed
CHECK (loss_confirmed IN ('Y', 'N') OR loss_confirmed IS NULL)
ENABLE VALIDATE;

ALTER TABLE stock_reconciliation
ADD CONSTRAINT ck_reconciliation_review_pair
CHECK (
       (reviewed_by_user_id IS NULL AND reviewed_at IS NULL)
    OR (reviewed_by_user_id IS NOT NULL AND reviewed_at IS NOT NULL)
)
ENABLE VALIDATE;

ALTER TABLE loss_record
ADD CONSTRAINT ck_loss_record_quantity
CHECK (loss_quantity > 0)
ENABLE VALIDATE;

ALTER TABLE audit_log
ADD CONSTRAINT ck_audit_event_type
CHECK (event_type IN ('CREATE', 'UPDATE', 'APPROVE', 'REVERSE', 'OTHER'))
ENABLE VALIDATE;


-- ============================================================
-- END OF SCRIPT
-- ============================================================

PROMPT All primary keys, foreign keys, UNIQUE and CHECK constraints have been added.

SELECT table_name,
       constraint_name,
       constraint_type,
       status,
       validated
FROM user_constraints
WHERE status <> 'ENABLED'
   OR validated <> 'VALIDATED'
ORDER BY table_name;