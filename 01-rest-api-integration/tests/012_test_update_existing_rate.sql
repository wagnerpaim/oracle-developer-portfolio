SET SERVEROUTPUT ON

DECLARE
    c_series_code CONSTANT NUMBER := 1;
    c_rate_date   CONSTANT DATE := DATE '2026-12-30';
    c_test_value  CONSTANT NUMBER := 0.00000001;

    v_control_id       NUMBER;
    v_original_rate    fx_exchange_rate.rate_value%TYPE;
    v_original_created fx_exchange_rate.created_at%TYPE;
    v_original_updated fx_exchange_rate.updated_at%TYPE;

    v_current_rate     fx_exchange_rate.rate_value%TYPE;
    v_current_created  fx_exchange_rate.created_at%TYPE;
    v_current_updated  fx_exchange_rate.updated_at%TYPE;

    v_log              fx_sync_log%ROWTYPE;
    v_log_count        NUMBER;

BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    -- Prevent other synchronization sessions during the test.
    SELECT control_id
      INTO v_control_id
      FROM fx_sync_control
     WHERE control_id = 1
       FOR UPDATE NOWAIT;

    -- Preserve the original record.
    SELECT rate_value,
           created_at,
           updated_at
      INTO v_original_rate,
           v_original_created,
           v_original_updated
      FROM fx_exchange_rate
     WHERE series_code = c_series_code
       AND rate_date = c_rate_date
       FOR UPDATE NOWAIT;

    DBMS_OUTPUT.PUT_LINE(
        'Original rate: ' || v_original_rate
    );

    -- Simulate an incorrect value without committing it.
    UPDATE fx_exchange_rate
       SET rate_value = c_test_value
     WHERE series_code = c_series_code
       AND rate_date = c_rate_date;

    DBMS_OUTPUT.PUT_LINE(
        'Temporary test rate: ' || c_test_value
    );

    -- Synchronize the selected exchange rate.
    pkg_fx_integration.sync_period(
        p_from_date   => c_rate_date,
        p_to_date     => c_rate_date,
        p_page_size   => 1,
        p_series_code => c_series_code
    );

    SELECT rate_value,
           created_at,
           updated_at
      INTO v_current_rate,
           v_current_created,
           v_current_updated
      FROM fx_exchange_rate
     WHERE series_code = c_series_code
       AND rate_date = c_rate_date;

    SELECT *
      INTO v_log
      FROM fx_sync_log
     WHERE series_code = c_series_code
       AND sync_mode = 'PERIOD'
       AND status = 'SUCCESS'
     ORDER BY log_id DESC
     FETCH FIRST 1 ROW ONLY;

    IF v_current_rate = c_test_value
       OR v_current_created <> v_original_created
       OR v_current_updated <= v_original_updated
       OR v_log.records_received <> 1
       OR v_log.records_updated <> 1
       OR v_log.records_inserted <> 0
       OR v_log.records_unchanged <> 0 THEN

        RAISE_APPLICATION_ERROR(
            -20980,
            'TEST FAILED: Exchange rate update is inconsistent.'
        );

    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Synchronized rate: ' || v_current_rate
    );

    DBMS_OUTPUT.PUT_LINE(
        'TEST PASSED: Existing rate updated.'
    );

    -- Restore the original record and remove the test success log.
    ROLLBACK;

    SELECT rate_value,
           created_at,
           updated_at
      INTO v_current_rate,
           v_current_created,
           v_current_updated
      FROM fx_exchange_rate
     WHERE series_code = c_series_code
       AND rate_date = c_rate_date;

    SELECT COUNT(*)
      INTO v_log_count
      FROM fx_sync_log
     WHERE log_id = v_log.log_id;

    IF v_current_rate <> v_original_rate
       OR v_current_created <> v_original_created
       OR v_current_updated <> v_original_updated
       OR v_log_count <> 0 THEN

        RAISE_APPLICATION_ERROR(
            -20981,
            'TEST FAILED: Original transaction state was not restored.'
        );

    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'TEST PASSED: Original record restored.'
    );

    DBMS_OUTPUT.PUT_LINE(
        'TEST PASSED: Uncommitted success log rolled back.'
    );

EXCEPTION

    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;

END;
/