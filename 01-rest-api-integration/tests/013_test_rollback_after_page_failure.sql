-- Integration test: deliberate DML failure on the second API page.
--
-- IMPORTANT: Run in a dedicated development SQLcl session, without
-- pending changes or a concurrent scheduled/manual synchronization.
-- The test temporarily creates a session-scoped failure trigger.
-- DDL commits implicitly, so creation occurs before the test DML
-- and cleanup rolls back the test DML before dropping the trigger.
-- No existing trigger is replaced.

SET SERVEROUTPUT ON

DECLARE

    c_series_code CONSTANT NUMBER := 1;
    c_first_date  CONSTANT DATE := DATE '2026-12-23';
    c_second_date CONSTANT DATE := DATE '2026-12-24';
    c_test_value  CONSTANT NUMBER := 0.00000001;

    v_session_id     VARCHAR2(24);
    v_control_id     NUMBER;
    v_exists         NUMBER;
    v_running_jobs   NUMBER;
    v_privileges     NUMBER;
    v_trigger_status VARCHAR2(7);
    v_log_before     NUMBER;
    v_log_count      NUMBER;
    v_cleanup_needed BOOLEAN := FALSE;

    v_first_before  fx_exchange_rate%ROWTYPE;
    v_second_before fx_exchange_rate%ROWTYPE;
    v_first_after   fx_exchange_rate%ROWTYPE;
    v_second_after  fx_exchange_rate%ROWTYPE;
    v_log           fx_sync_log%ROWTYPE;

    -- The rollback must happen before DROP TRIGGER (implicit DDL commit).
    PROCEDURE cleanup IS
    BEGIN

        ROLLBACK;

        IF v_cleanup_needed THEN

            SELECT COUNT(*)
              INTO v_exists
              FROM user_triggers
             WHERE trigger_name = 'TRG_FX_TEST_PAGE_FAILURE_013';

            IF v_exists > 0 THEN
                EXECUTE IMMEDIATE 'DROP TRIGGER TRG_FX_TEST_PAGE_FAILURE_013';
            END IF;

            v_cleanup_needed := FALSE;

        END IF;

    END cleanup;

BEGIN

    -- Fail before any test DML if the prerequisites are not satisfied.
    SELECT COUNT(*)
      INTO v_privileges
      FROM session_privs
     WHERE privilege = 'CREATE TRIGGER';

    IF v_privileges = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20983,
            'TEST SETUP FAILED: CREATE TRIGGER privilege required.'
        );
    END IF;

    SELECT COUNT(*)
      INTO v_running_jobs
      FROM user_scheduler_running_jobs
     WHERE job_name = 'JOB_FX_SYNC_DAILY';

    IF v_running_jobs > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20984,
            'TEST SETUP FAILED: Wait for the scheduled job to finish.'
        );
    END IF;

    SELECT COUNT(*)
      INTO v_exists
      FROM user_triggers
     WHERE trigger_name = 'TRG_FX_TEST_PAGE_FAILURE_013';

    IF v_exists > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20985,
            'TEST SETUP FAILED: Test trigger already exists. Inspect it first.'
        );
    END IF;

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    v_session_id := DBMS_SESSION.UNIQUE_SESSION_ID;

    -- Use CREATE, not CREATE OR REPLACE. The trigger is limited to this
    -- database session, this series/date, and correction of the fake value.
    v_cleanup_needed := TRUE;

    EXECUTE IMMEDIATE REPLACE(
        q'[
            CREATE TRIGGER trg_fx_test_page_failure_013
            BEFORE UPDATE OF rate_value ON fx_exchange_rate
            FOR EACH ROW
            BEGIN
                IF DBMS_SESSION.UNIQUE_SESSION_ID = #SESSION_ID#
                   AND :OLD.series_code = 1
                   AND :OLD.rate_date = DATE '2026-12-24'
                   AND :OLD.rate_value = 0.00000001
                   AND :NEW.rate_value <> :OLD.rate_value THEN

                    RAISE_APPLICATION_ERROR(
                        -20982,
                        'Injected test failure on second page.'
                    );

                END IF;
            END;
        ]',
        '#SESSION_ID#',
        DBMS_ASSERT.ENQUOTE_LITERAL(v_session_id)
    );

    SELECT status
      INTO v_trigger_status
      FROM user_objects
     WHERE object_name = 'TRG_FX_TEST_PAGE_FAILURE_013'
       AND object_type = 'TRIGGER';

    IF v_trigger_status <> 'VALID' THEN
        RAISE_APPLICATION_ERROR(
            -20986,
            'TEST SETUP FAILED: Temporary trigger is invalid.'
        );
    END IF;

    -- Prevent a concurrent synchronization while the test is running.
    SELECT control_id
      INTO v_control_id
      FROM fx_sync_control
     WHERE control_id = 1
       FOR UPDATE NOWAIT;

    SELECT *
      INTO v_first_before
      FROM fx_exchange_rate
     WHERE series_code = c_series_code
       AND rate_date = c_first_date
       FOR UPDATE NOWAIT;

    SELECT *
      INTO v_second_before
      FROM fx_exchange_rate
     WHERE series_code = c_series_code
       AND rate_date = c_second_date
       FOR UPDATE NOWAIT;

    IF v_first_before.rate_value = c_test_value
       OR v_second_before.rate_value = c_test_value THEN

        RAISE_APPLICATION_ERROR(
            -20987,
            'TEST SETUP FAILED: A stored rate already equals the test value.'
        );

    END IF;

    SELECT NVL(MAX(log_id), 0)
      INTO v_log_before
      FROM fx_sync_log;

    -- These two changes are deliberately outside RUN_SYNC's savepoint.
    -- The trigger does not fire while setting the fake rate.
    UPDATE fx_exchange_rate
       SET rate_value = c_test_value
     WHERE series_code = c_series_code
       AND rate_date IN (c_first_date, c_second_date);

    IF SQL%ROWCOUNT <> 2 THEN
        RAISE_APPLICATION_ERROR(
            -20988,
            'TEST SETUP FAILED: Expected exactly two test records.'
        );
    END IF;

    BEGIN

        -- Page 1 updates 23/12; page 2 updates 24/12 and raises -20982.
        pkg_fx_integration.sync_period(
            p_from_date   => c_first_date,
            p_to_date     => c_second_date,
            p_page_size   => 1,
            p_series_code => c_series_code
        );

        RAISE_APPLICATION_ERROR(
            -20999,
            'TEST FAILED: Expected the injected failure on page two.'
        );

    EXCEPTION

        WHEN OTHERS THEN
            IF SQLCODE = -20982 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'TEST PASSED: Controlled failure on second page.'
                );
            ELSE
                RAISE;
            END IF;

    END;

    -- RUN_SYNC must undo the first successful page while preserving
    -- the caller's temporary values that predate its savepoint.
    SELECT *
      INTO v_first_after
      FROM fx_exchange_rate
     WHERE series_code = c_series_code
       AND rate_date = c_first_date;

    SELECT *
      INTO v_second_after
      FROM fx_exchange_rate
     WHERE series_code = c_series_code
       AND rate_date = c_second_date;

    IF v_first_after.rate_value <> c_test_value
       OR v_second_after.rate_value <> c_test_value
       OR v_first_after.created_at <> v_first_before.created_at
       OR v_second_after.created_at <> v_second_before.created_at
       OR v_first_after.updated_at <> v_first_before.updated_at
       OR v_second_after.updated_at <> v_second_before.updated_at THEN

        RAISE_APPLICATION_ERROR(
            -20989,
            'TEST FAILED: Package savepoint did not restore both test rows.'
        );

    END IF;

    SELECT *
      INTO v_log
      FROM fx_sync_log
     WHERE log_id > v_log_before
       AND series_code = c_series_code
       AND sync_mode = 'PERIOD'
       AND status = 'ERROR'
       AND INSTR(error_message, 'ORA-20982') > 0
     ORDER BY log_id DESC
     FETCH FIRST 1 ROW ONLY;

    IF NVL(v_log.http_status, -1) <> 200
       OR NVL(v_log.http_requests, -1) <> 2
       OR NVL(v_log.pages_processed, -1) <> 1
       OR v_log.records_received <> 2
       OR v_log.records_inserted <> 0
       OR v_log.records_updated <> 0
       OR v_log.records_unchanged <> 0 THEN

        RAISE_APPLICATION_ERROR(
            -20990,
            'TEST FAILED: Expected one processed page and zero retained DML.'
        );

    END IF;

    DBMS_OUTPUT.PUT_LINE('HTTP requests: ' || v_log.http_requests);
    DBMS_OUTPUT.PUT_LINE('Pages processed before failure: ' || v_log.pages_processed);
    DBMS_OUTPUT.PUT_LINE('Records received: ' || v_log.records_received);
    DBMS_OUTPUT.PUT_LINE('Retained inserts: ' || v_log.records_inserted);
    DBMS_OUTPUT.PUT_LINE('Retained updates: ' || v_log.records_updated);
    DBMS_OUTPUT.PUT_LINE('TEST PASSED: First page rolled back to package savepoint.');

    -- Undo the caller's temporary changes before dropping the trigger.
    cleanup;

    SELECT *
      INTO v_first_after
      FROM fx_exchange_rate
     WHERE series_code = c_series_code
       AND rate_date = c_first_date;

    SELECT *
      INTO v_second_after
      FROM fx_exchange_rate
     WHERE series_code = c_series_code
       AND rate_date = c_second_date;

    IF v_first_after.rate_value <> v_first_before.rate_value
       OR v_second_after.rate_value <> v_second_before.rate_value
       OR v_first_after.created_at <> v_first_before.created_at
       OR v_second_after.created_at <> v_second_before.created_at
       OR v_first_after.updated_at <> v_first_before.updated_at
       OR v_second_after.updated_at <> v_second_before.updated_at THEN

        RAISE_APPLICATION_ERROR(
            -20981,
            'TEST FAILED: Original data and timestamps were not restored.'
        );

    END IF;

    SELECT COUNT(*)
      INTO v_log_count
      FROM fx_sync_log
     WHERE log_id = v_log.log_id
       AND status = 'ERROR';

    IF v_log_count <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20980,
            'TEST FAILED: Autonomous error log did not survive rollback.'
        );
    END IF;

    SELECT COUNT(*)
      INTO v_exists
      FROM user_triggers
     WHERE trigger_name = 'TRG_FX_TEST_PAGE_FAILURE_013';

    IF v_exists <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20979,
            'TEST FAILED: Temporary trigger remains in the schema.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('TEST PASSED: Original rates and timestamps restored.');
    DBMS_OUTPUT.PUT_LINE('TEST PASSED: Autonomous error log preserved.');
    DBMS_OUTPUT.PUT_LINE('TEST PASSED: Temporary trigger removed.');

EXCEPTION

    WHEN OTHERS THEN

        BEGIN

            cleanup;

        EXCEPTION

            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Cleanup error: ' || SQLERRM);
                DBMS_OUTPUT.PUT_LINE(
                    'After confirming the test stopped, inspect and remove '
                    || 'TRG_FX_TEST_PAGE_FAILURE_013 if created by this test.'
                );

        END;

        RAISE;

END;
/

SELECT log_id,
       series_code,
       status,
       http_status,
       http_requests,
       pages_processed,
       records_received,
       records_inserted,
       records_updated,
       error_message
  FROM fx_sync_log
 ORDER BY log_id DESC
 FETCH FIRST 3 ROWS ONLY;

SELECT trigger_name,
       status
  FROM user_triggers
 WHERE trigger_name = 'TRG_FX_TEST_PAGE_FAILURE_013';
