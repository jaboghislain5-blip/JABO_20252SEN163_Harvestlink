
-- ============================================================
-- Project: HarvestLink Rwanda
-- Student: JABO Ghislain
-- Student ID: 20252SEN163
-- Group: I
-- Course: INSY 8311 - Database Development with PL/SQL
-- Object: PKG_STOCK_RECONCILIATION BODY
-- Purpose: Process submitted stock counts in bulk.
-- ============================================================

CREATE OR REPLACE PACKAGE BODY pkg_stock_reconciliation
AS

    -- ========================================================
    -- PART 1: COLLECTION TYPES FOR BULK PROCESSING
    -- ========================================================

    TYPE t_count_detail_id_tab IS TABLE OF
        count_detail.count_detail_id%TYPE
        INDEX BY PLS_INTEGER;

    TYPE t_quantity_tab IS TABLE OF
        NUMBER
        INDEX BY PLS_INTEGER;

    TYPE t_status_tab IS TABLE OF
        VARCHAR2(30)
        INDEX BY PLS_INTEGER;

    TYPE t_findings_tab IS TABLE OF
        VARCHAR2(1000)
        INDEX BY PLS_INTEGER;


    -- ========================================================
    -- PART 2: EXPLICIT CURSOR
    -- Retrieves submitted count details not yet reconciled.
    -- ========================================================

    CURSOR c_pending_details (
        cp_cooperative_id IN cooperative.cooperative_id%TYPE
    )
    IS
        SELECT
            cd.count_detail_id,
            cd.counted_quantity,

            fn_get_stock_balance(
                cd.coop_crop_id,
                cd.location_id
            ) AS book_quantity

        FROM count_detail cd

        JOIN physical_stock_count psc
            ON cd.count_id = psc.count_id

        WHERE psc.cooperative_id = cp_cooperative_id
          AND psc.count_status = 'SUBMITTED'

          AND NOT EXISTS (
              SELECT 1
              FROM stock_reconciliation sr
              WHERE sr.count_detail_id = cd.count_detail_id
          )

        ORDER BY cd.count_detail_id;


    -- ========================================================
    -- PART 3: PRIVATE FUNCTION
    -- Determines whether a stock discrepancy exists.
    -- This function is hidden outside the package.
    -- ========================================================

    FUNCTION fn_classify_discrepancy (
        p_counted_quantity IN NUMBER,
        p_book_quantity IN NUMBER
    )
    RETURN VARCHAR2
    IS
    BEGIN
        IF p_counted_quantity = p_book_quantity THEN
            RETURN 'NO_DISCREPANCY';
        ELSE
            RETURN 'DISCREPANCY_FOUND';
        END IF;
    END fn_classify_discrepancy;


    -- ========================================================
    -- PART 4: PRIVATE PROCEDURE
    -- Records the completed reconciliation batch in AUDIT_LOG.
    -- This procedure is hidden outside the package.
    -- ========================================================

    PROCEDURE pr_write_batch_audit (
        p_cooperative_id IN cooperative.cooperative_id%TYPE,
        p_user_id IN system_user.user_id%TYPE,
        p_processed_count IN PLS_INTEGER,
        p_discrepancy_count IN PLS_INTEGER
    )
    IS
    BEGIN
        IF p_processed_count > 0 THEN

            INSERT INTO audit_log (
                user_id,
                event_type,
                entity_name,
                record_key,
                event_at,
                old_value_summary,
                new_value_summary
            )
            VALUES (
                p_user_id,
                'UPDATE',
                'STOCK_RECONCILIATION',

                'COOPERATIVE:'
                    || TO_CHAR(p_cooperative_id)
                    || ':BATCH',

                SYSTIMESTAMP,

                'Submitted stock count details awaiting reconciliation.',

                'Processed details: '
                    || TO_CHAR(p_processed_count)
                    || '; Discrepancies found: '
                    || TO_CHAR(p_discrepancy_count)
            );

        END IF;
    END pr_write_batch_audit;


    -- ========================================================
    -- PART 5: PUBLIC PROCEDURE IMPLEMENTATION
    -- Processes submitted count details in batches of 100.
    -- ========================================================

    PROCEDURE pr_process_submitted_counts (
        p_cooperative_id IN cooperative.cooperative_id%TYPE,
        p_processed_by_user_id IN system_user.user_id%TYPE,
        p_processed_count OUT PLS_INTEGER,
        p_discrepancy_count OUT PLS_INTEGER
    )
    IS
        v_cooperative_id cooperative.cooperative_id%TYPE;
        v_user_cooperative_id system_user.cooperative_id%TYPE;
        v_user_active system_user.is_active%TYPE;

        v_discrepancy_count PLS_INTEGER := 0;

        -- Collections used by BULK COLLECT.
        l_count_detail_ids t_count_detail_id_tab;
        l_counted_quantities t_quantity_tab;
        l_book_quantities t_quantity_tab;

        -- Collections used by FORALL.
        l_discrepancy_statuses t_status_tab;
        l_investigation_statuses t_status_tab;
        l_investigation_findings t_findings_tab;

        -- User-defined exceptions.
        e_invalid_input EXCEPTION;
        e_cooperative_not_found EXCEPTION;
        e_user_not_found EXCEPTION;
        e_wrong_cooperative EXCEPTION;
        e_inactive_user EXCEPTION;

    BEGIN
        -- Initialize output parameters.
        p_processed_count := 0;
        p_discrepancy_count := 0;

        -- Establish transaction savepoint.
        SAVEPOINT sp_process_submitted_counts;


        -- ====================================================
        -- STEP 1: VALIDATE INPUTS
        -- ====================================================

        IF p_cooperative_id IS NULL
           OR p_processed_by_user_id IS NULL THEN

            RAISE e_invalid_input;
        END IF;


        -- ====================================================
        -- STEP 2: CHECK COOPERATIVE
        -- ====================================================

        BEGIN
            SELECT cooperative_id
            INTO v_cooperative_id
            FROM cooperative
            WHERE cooperative_id = p_cooperative_id;

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE e_cooperative_not_found;
        END;


        -- ====================================================
        -- STEP 3: CHECK PROCESSING USER
        -- ====================================================

        BEGIN
            SELECT cooperative_id, is_active
            INTO v_user_cooperative_id, v_user_active
            FROM system_user
            WHERE user_id = p_processed_by_user_id;

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE e_user_not_found;
        END;


        IF v_user_cooperative_id <> v_cooperative_id THEN
            RAISE e_wrong_cooperative;
        END IF;


        IF v_user_active <> 'Y' THEN
            RAISE e_inactive_user;
        END IF;


        -- ====================================================
        -- STEP 4: OPEN THE EXPLICIT CURSOR
        -- ====================================================

        OPEN c_pending_details(v_cooperative_id);


        -- ====================================================
        -- STEP 5: FETCH RECORDS IN BATCHES OF 100
        -- ====================================================

        LOOP

            FETCH c_pending_details

            BULK COLLECT INTO
                l_count_detail_ids,
                l_counted_quantities,
                l_book_quantities

            LIMIT 100;


            -- Stop when no more records are available.
            EXIT WHEN l_count_detail_ids.COUNT = 0;


            -- =================================================
            -- STEP 6: CLASSIFY EACH STOCK COUNT
            -- =================================================

            FOR i IN 1 .. l_count_detail_ids.COUNT
            LOOP

                l_discrepancy_statuses(i) :=
                    fn_classify_discrepancy(
                        l_counted_quantities(i),
                        l_book_quantities(i)
                    );


                IF l_discrepancy_statuses(i) = 'DISCREPANCY_FOUND'
                THEN

                    l_investigation_statuses(i) := 'PENDING';

                    l_investigation_findings(i) :=
                        'Physical quantity differs from calculated book quantity. Investigation required.';

                    v_discrepancy_count :=
                        v_discrepancy_count + 1;

                ELSE

                    l_investigation_statuses(i) := 'NOT_REQUIRED';

                    l_investigation_findings(i) :=
                        'Physical quantity matches calculated book quantity.';

                END IF;

            END LOOP;


            -- =================================================
            -- STEP 7: INSERT RECONCILIATIONS USING FORALL
            -- =================================================

            FORALL i IN 1 .. l_count_detail_ids.COUNT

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

                VALUES (
                    l_count_detail_ids(i),
                    l_book_quantities(i),
                    l_discrepancy_statuses(i),
                    l_investigation_statuses(i),
                    l_investigation_findings(i),
                    'N',
                    NULL,
                    NULL
                );


            -- Count successfully processed details.
            p_processed_count :=
                p_processed_count + l_count_detail_ids.COUNT;


        END LOOP;


        -- ====================================================
        -- STEP 8: CLOSE THE CURSOR
        -- ====================================================

        CLOSE c_pending_details;


        -- ====================================================
        -- STEP 9: RECORD BATCH AUDIT EVENT
        -- ====================================================

        pr_write_batch_audit(
            v_cooperative_id,
            p_processed_by_user_id,
            p_processed_count,
            v_discrepancy_count
        );


        -- Return discrepancy count.
        p_discrepancy_count := v_discrepancy_count;


    EXCEPTION

        WHEN e_invalid_input THEN

            IF c_pending_details%ISOPEN THEN
                CLOSE c_pending_details;
            END IF;

            ROLLBACK TO sp_process_submitted_counts;

            p_processed_count := 0;
            p_discrepancy_count := 0;

            RAISE_APPLICATION_ERROR(
                -20601,
                'Cooperative ID and processing user ID are required.'
            );


        WHEN e_cooperative_not_found THEN

            IF c_pending_details%ISOPEN THEN
                CLOSE c_pending_details;
            END IF;

            ROLLBACK TO sp_process_submitted_counts;

            p_processed_count := 0;
            p_discrepancy_count := 0;

            RAISE_APPLICATION_ERROR(
                -20602,
                'Cooperative does not exist.'
            );


        WHEN e_user_not_found THEN

            IF c_pending_details%ISOPEN THEN
                CLOSE c_pending_details;
            END IF;

            ROLLBACK TO sp_process_submitted_counts;

            p_processed_count := 0;
            p_discrepancy_count := 0;

            RAISE_APPLICATION_ERROR(
                -20603,
                'Processing user does not exist.'
            );


        WHEN e_wrong_cooperative THEN

            IF c_pending_details%ISOPEN THEN
                CLOSE c_pending_details;
            END IF;

            ROLLBACK TO sp_process_submitted_counts;

            p_processed_count := 0;
            p_discrepancy_count := 0;

            RAISE_APPLICATION_ERROR(
                -20604,
                'Processing user must belong to the selected cooperative.'
            );


        WHEN e_inactive_user THEN

            IF c_pending_details%ISOPEN THEN
                CLOSE c_pending_details;
            END IF;

            ROLLBACK TO sp_process_submitted_counts;

            p_processed_count := 0;
            p_discrepancy_count := 0;

            RAISE_APPLICATION_ERROR(
                -20605,
                'Inactive users cannot process stock reconciliations.'
            );


        WHEN OTHERS THEN

            IF c_pending_details%ISOPEN THEN
                CLOSE c_pending_details;
            END IF;

            ROLLBACK TO sp_process_submitted_counts;

            p_processed_count := 0;
            p_discrepancy_count := 0;

            RAISE_APPLICATION_ERROR(
                -20699,
                'PKG_STOCK_RECONCILIATION failed: ' || SQLERRM
            );

    END pr_process_submitted_counts;


END pkg_stock_reconciliation;
/

SHOW ERRORS PACKAGE BODY pkg_stock_reconciliation;
