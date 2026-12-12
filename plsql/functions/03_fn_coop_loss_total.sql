
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: FN_COOP_LOSS_TOTAL
-- Purpose: Calculate confirmed losses for a cooperative,
--          unit of measure and selected period.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_coop_loss_total (
    p_cooperative_id IN cooperative.cooperative_id%TYPE,
    p_unit_of_measure IN loss_record.unit_of_measure%TYPE,
    p_start_date IN loss_record.confirmed_at%TYPE,
    p_end_date IN loss_record.confirmed_at%TYPE
)
RETURN NUMBER
IS
    l_cooperative_exists NUMBER;
    l_total_loss NUMBER(14,3);

    e_invalid_cooperative EXCEPTION;
    e_cooperative_not_found EXCEPTION;
    e_unit_required EXCEPTION;
    e_invalid_period EXCEPTION;

BEGIN
    -- 1. Validate cooperative ID.
    IF p_cooperative_id IS NULL THEN
        RAISE e_invalid_cooperative;
    END IF;

    BEGIN
        SELECT 1
        INTO l_cooperative_exists
        FROM cooperative
        WHERE cooperative_id = p_cooperative_id;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_cooperative_not_found;
    END;

    -- 2. Validate unit of measure.
    IF p_unit_of_measure IS NULL THEN
        RAISE e_unit_required;
    END IF;

    -- 3. Validate date period.
    -- The end date is exclusive.
    IF p_start_date IS NULL
       OR p_end_date IS NULL
       OR p_end_date <= p_start_date THEN
        RAISE e_invalid_period;
    END IF;

    -- 4. Calculate confirmed losses.
    SELECT NVL(SUM(lr.loss_quantity), 0)
    INTO l_total_loss
    FROM loss_record lr
    JOIN stock_reconciliation sr
        ON lr.reconciliation_id = sr.reconciliation_id
    JOIN count_detail cd
        ON sr.count_detail_id = cd.count_detail_id
    JOIN physical_stock_count psc
        ON cd.count_id = psc.count_id
    WHERE psc.cooperative_id = p_cooperative_id
      AND lr.unit_of_measure = p_unit_of_measure
      AND lr.confirmed_at >= p_start_date
      AND lr.confirmed_at < p_end_date
      AND sr.loss_confirmed = 'Y';

    RETURN l_total_loss;

EXCEPTION
    WHEN e_invalid_cooperative THEN
        RAISE_APPLICATION_ERROR(
            -20071,
            'Cooperative ID is required.'
        );

    WHEN e_cooperative_not_found THEN
        RAISE_APPLICATION_ERROR(
            -20072,
            'Cooperative does not exist.'
        );

    WHEN e_unit_required THEN
        RAISE_APPLICATION_ERROR(
            -20073,
            'Unit of measure is required.'
        );

    WHEN e_invalid_period THEN
        RAISE_APPLICATION_ERROR(
            -20074,
            'Invalid date period. End date must be after start date.'
        );

    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20079,
            'FN_COOP_LOSS_TOTAL failed: ' || SQLERRM
        );
END fn_coop_loss_total;
/

SHOW ERRORS FUNCTION fn_coop_loss_total;
