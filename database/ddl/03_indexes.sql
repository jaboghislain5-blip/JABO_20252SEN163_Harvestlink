-- ============================================================
-- Script: 03_indexes.sql
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Project: HarvestLink Rwanda
-- Course: INSY 8311 - Database Development with PL/SQL
-- PDB: I_20252SEN163_JABO_HARVEST_DB
-- Purpose: Create indexes for performance and FK lookups.
-- Index tablespace: HARVEST_IDX
-- ============================================================

SET DEFINE OFF;

PROMPT Creating HarvestLink Rwanda indexes...

-- ============================================================
-- PART 1: NISR SURVEY / REFERENCE MODEL INDEXES
-- ============================================================

-- Helps find survey segments belonging to a district.
CREATE INDEX idx_survey_segment_district_id
ON survey_segment (district_id)
TABLESPACE harvest_idx;

-- Helps join crops to their categories.
CREATE INDEX idx_crop_category_id
ON crop (category_id)
TABLESPACE harvest_idx;

-- Supports the composite foreign key from observations to plots.
CREATE INDEX idx_plot_crop_obs_plot_key
ON plot_crop_observation (
    segment_id,
    farmer_local_id,
    plot_no
)
TABLESPACE harvest_idx;

-- Helps search observations by crop.
CREATE INDEX idx_plot_crop_obs_crop_id
ON plot_crop_observation (crop_id)
TABLESPACE harvest_idx;


-- ============================================================
-- PART 2: USER AND COOPERATIVE INDEXES
-- ============================================================

-- Helps find users belonging to a cooperative.
CREATE INDEX idx_system_user_cooperative_id
ON system_user (cooperative_id)
TABLESPACE harvest_idx;

-- Enforces case-insensitive username uniqueness.
CREATE UNIQUE INDEX idx_system_user_username_upper
ON system_user (UPPER(username))
TABLESPACE harvest_idx;


-- ============================================================
-- PART 3: PRODUCE RECEIPT INDEXES
-- ============================================================

-- Helps search receipt history by member.
CREATE INDEX idx_produce_receipt_member_id
ON produce_receipt (member_id)
TABLESPACE harvest_idx;

-- Helps find receipts recorded by a particular user.
CREATE INDEX idx_produce_receipt_received_by
ON produce_receipt (received_by_user_id)
TABLESPACE harvest_idx;

-- Helps retrieve all detail lines belonging to a receipt.
CREATE INDEX idx_receipt_detail_receipt_id
ON receipt_detail (receipt_id)
TABLESPACE harvest_idx;

-- Helps search receipt lines by crop.
CREATE INDEX idx_receipt_detail_coop_crop_id
ON receipt_detail (coop_crop_id)
TABLESPACE harvest_idx;


-- ============================================================
-- PART 4: STOCK MOVEMENT INDEXES
-- ============================================================

-- Composite index for searching crop movement history by date.
CREATE INDEX idx_stock_movement_crop_time
ON stock_movement (coop_crop_id, moved_at)
TABLESPACE harvest_idx;

-- Helps find movements from a particular location.
CREATE INDEX idx_stock_movement_from_location_id
ON stock_movement (from_location_id)
TABLESPACE harvest_idx;

-- Helps find movements into a particular location.
CREATE INDEX idx_stock_movement_to_location_id
ON stock_movement (to_location_id)
TABLESPACE harvest_idx;

-- Helps search movements recorded by a particular user.
CREATE INDEX idx_stock_movement_recorded_by
ON stock_movement (recorded_by_user_id)
TABLESPACE harvest_idx;

-- Helps find movements linked to receipt details.
CREATE INDEX idx_stock_movement_receipt_detail
ON stock_movement (receipt_detail_id)
TABLESPACE harvest_idx;


-- ============================================================
-- PART 5: PHYSICAL STOCK COUNT INDEXES
-- ============================================================

-- Helps find physical counts created by a particular user.
CREATE INDEX idx_physical_stock_count_created_by
ON physical_stock_count (created_by_user_id)
TABLESPACE harvest_idx;

-- Helps find physical counts reviewed by a particular user.
CREATE INDEX idx_physical_stock_count_reviewed_by
ON physical_stock_count (reviewed_by_user_id)
TABLESPACE harvest_idx;


-- ============================================================
-- PART 6: COUNT DETAIL INDEXES
-- ============================================================

-- Supports searches by storage location and crop.
CREATE INDEX idx_count_detail_location_crop
ON count_detail (location_id, coop_crop_id)
TABLESPACE harvest_idx;

-- Helps find count details for a particular crop.
CREATE INDEX idx_count_detail_coop_crop_id
ON count_detail (coop_crop_id)
TABLESPACE harvest_idx;


-- ============================================================
-- PART 7: RECONCILIATION AND LOSS INDEXES
-- ============================================================

-- Helps find reconciliations reviewed by a particular user.
CREATE INDEX idx_stock_reconciliation_reviewed_by
ON stock_reconciliation (reviewed_by_user_id)
TABLESPACE harvest_idx;

-- Helps retrieve losses associated with a reconciliation.
CREATE INDEX idx_loss_record_reconciliation_id
ON loss_record (reconciliation_id)
TABLESPACE harvest_idx;

-- Helps find losses confirmed by a particular user.
CREATE INDEX idx_loss_record_confirmed_by
ON loss_record (confirmed_by_user_id)
TABLESPACE harvest_idx;

-- Helps generate reports based on loss confirmation dates.
CREATE INDEX idx_loss_record_confirmed_at
ON loss_record (confirmed_at)
TABLESPACE harvest_idx;


-- ============================================================
-- PART 8: AUDIT LOG INDEXES
-- ============================================================

-- Helps retrieve audit events associated with a user.
CREATE INDEX idx_audit_log_user_id
ON audit_log (user_id)
TABLESPACE harvest_idx;

-- Helps search audit events by date and time.
CREATE INDEX idx_audit_log_event_at
ON audit_log (event_at)
TABLESPACE harvest_idx;


-- ============================================================
-- END OF SCRIPT
-- ============================================================

PROMPT All 25 HarvestLink Rwanda indexes have been created.