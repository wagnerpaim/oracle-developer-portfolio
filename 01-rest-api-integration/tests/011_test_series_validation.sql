-- No HTTP requests are expected in these four validation scenarios.
-- The EUR disabled-state change is temporary and rolled back.
-- Run in a dedicated session with no pending unrelated changes.

SET SERVEROUTPUT ON

DECLARE
    v_unknown_count NUMBER;
    v_eur_active    fx_currency_series.is_active%TYPE;
BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    -- An invalid numeric series identifier.
    BEGIN
        pkg_fx_integration.sync_rates(p_series_code => -1);
        RAISE_APPLICATION_ERROR(-20999, 'TEST FAILED: Invalid series accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20017 THEN
                DBMS_OUTPUT.PUT_LINE('TEST PASSED: Invalid series rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- A positive but unregistered series identifier.
    SELECT COUNT(*)
      INTO v_unknown_count
      FROM fx_currency_series
     WHERE series_code = 9999999999;

    IF v_unknown_count <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20996,
            'TEST SETUP FAILED: The unknown test series is registered.'
        );
    END IF;

    BEGIN
        pkg_fx_integration.sync_rates(p_series_code => 9999999999);
        RAISE_APPLICATION_ERROR(-20999, 'TEST FAILED: Unknown series accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20018 THEN
                DBMS_OUTPUT.PUT_LINE('TEST PASSED: Unknown series rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Disable EUR temporarily. RUN_SYNC must not commit this change.
    UPDATE fx_currency_series
       SET is_active = 'N'
     WHERE series_code = 21619
       AND is_active = 'Y';

    IF SQL%ROWCOUNT <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20997,
            'TEST SETUP FAILED: Expected an active EUR configuration.'
        );
    END IF;

    BEGIN
        pkg_fx_integration.sync_rates(p_series_code => 21619);
        RAISE_APPLICATION_ERROR(-20999, 'TEST FAILED: Inactive series accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20019 THEN
                DBMS_OUTPUT.PUT_LINE('TEST PASSED: Inactive series rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Undo the temporary configuration change.
    ROLLBACK;

    SELECT is_active
      INTO v_eur_active
      FROM fx_currency_series
     WHERE series_code = 21619;

    IF v_eur_active <> 'Y' THEN
        RAISE_APPLICATION_ERROR(
            -20998,
            'TEST FAILED: EUR configuration was not restored.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('TEST PASSED: EUR configuration restored.');

    BEGIN
        pkg_fx_integration.sync_rates(
            p_series_code      => 1,
            p_execution_source => 'INVALID'
        );
        RAISE_APPLICATION_ERROR(-20999, 'TEST FAILED: Invalid execution source accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20020 THEN
                DBMS_OUTPUT.PUT_LINE('TEST PASSED: Invalid execution source rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    ROLLBACK;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

SELECT series_code,
       is_active
  FROM fx_currency_series
 ORDER BY series_code;

SELECT log_id,
       series_code,
       sync_mode,
       execution_source,
       status,
       http_status,
       http_requests,
       error_message
  FROM fx_sync_log
 ORDER BY log_id DESC
 FETCH FIRST 4 ROWS ONLY;
