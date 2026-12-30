-- Live integration test for a valid empty period, followed by
-- a local validation test for an inverted date range.
-- Run in a dedicated SQLcl session with no concurrent integration tests.

SET SERVEROUTPUT ON

DECLARE
    v_total_before NUMBER;
    v_total_after  NUMBER;
    v_received     NUMBER;
    v_status       fx_sync_log.status%TYPE;
BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    SELECT COUNT(*)
      INTO v_total_before
      FROM fx_exchange_rate;

    -- This date was absent from the observed BCB response.
    pkg_fx_integration.sync_period(
        p_from_date => DATE '2026-12-26',
        p_to_date   => DATE '2026-12-26',
        p_page_size => 2
    );

    SELECT COUNT(*)
      INTO v_total_after
      FROM fx_exchange_rate;

    SELECT status, records_received
      INTO v_status, v_received
      FROM fx_sync_log
     ORDER BY log_id DESC
     FETCH FIRST 1 ROW ONLY;

    IF v_total_before <> v_total_after
       OR v_status <> 'SUCCESS'
       OR v_received <> 0 THEN

        RAISE_APPLICATION_ERROR(
            -20992,
            'TEST FAILED: Expected a successful empty synchronization.'
        );

    END IF;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('TEST PASSED: Empty period accepted.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    BEGIN

        pkg_fx_integration.sync_period(
            p_from_date => DATE '2026-12-30',
            p_to_date   => DATE '2026-12-23',
            p_page_size => 2
        );

        RAISE_APPLICATION_ERROR(
            -20999,
            'TEST FAILED: Expected invalid period error.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20012 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'TEST PASSED: Invalid period rejected.'
                );
            ELSE
                RAISE;
            END IF;
    END;

END;
/

ROLLBACK;

SELECT log_id,
       status,
       http_status,
       records_received,
       error_message
  FROM fx_sync_log
 ORDER BY log_id DESC
 FETCH FIRST 3 ROWS ONLY;
