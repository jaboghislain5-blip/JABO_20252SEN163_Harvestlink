
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: PKG_STOCK_RECONCILIATION
-- Purpose: Public interface for stock reconciliation.
-- ============================================================

CREATE OR REPLACE PACKAGE pkg_stock_reconciliation
AS

    PROCEDURE pr_process_submitted_counts (
        p_cooperative_id IN cooperative.cooperative_id%TYPE,
        p_processed_by_user_id IN system_user.user_id%TYPE,
        p_processed_count OUT PLS_INTEGER,
        p_discrepancy_count OUT PLS_INTEGER
    );

END pkg_stock_reconciliation;
/

SHOW ERRORS PACKAGE pkg_stock_reconciliation;
