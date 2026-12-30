-- Reprocess the observed EUR period with multiple pages.
-- Run after 009_test_eur_initial_load.sql in a dedicated SQLcl session.

SET SERVEROUTPUT ON

DECLARE
    v_total_before NUMBER;
    v_total_after  NUMBER;
    v_log          fx_sync_log%ROWTYPE;
BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    SELECT COUNT(*)
      INTO v_total_before
      FROM fx_exchange_rate
     WHERE series_code = 21619;

    pkg_fx_integration.sync_period(
        p_from_date   => DATE '2026-12-23',
        p_to_date     => DATE '2026-12-30',
        p_page_size   => 2,
        p_series_code => 21619
    );

    SELECT COUNT(*)
      INTO v_total_after
      FROM fx_exchange_rate
     WHERE series_code = 21619;

    SELECT *
      INTO v_log
      FROM fx_sync_log
     WHERE series_code = 21619
       AND sync_mode = 'PERIOD'
       AND status = 'SUCCESS'
     ORDER BY log_id DESC
     FETCH FIRST 1 ROW ONLY;

    IF v_total_before <> v_total_after
       OR v_log.records_received <> 5
       OR v_log.records_inserted <> 0
       OR NVL(v_log.http_requests, -1) <> 4
       OR NVL(v_log.pages_processed, -1) <> 3
       OR NVL(v_log.requested_from_date, DATE '1900-01-01')
            <> DATE '2026-12-23'
       OR NVL(v_log.requested_to_date, DATE '1900-01-01')
            <> DATE '2026-12-30' THEN

        RAISE_APPLICATION_ERROR(
            -20995,
            'TEST FAILED: Expected five known EUR rates across three pages.'
        );

    END IF;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('TEST PASSED: EUR historical pagination and idempotence.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

SELECT s.base_currency,
       s.quote_currency,
       r.rate_date,
       r.rate_value
  FROM fx_exchange_rate r
  JOIN fx_currency_series s
    ON s.series_code = r.series_code
 WHERE r.rate_date BETWEEN DATE '2026-12-23' AND DATE '2026-12-30'
 ORDER BY r.rate_date, s.base_currency;

SELECT log_id,
       series_code,
       sync_mode,
       status,
       http_status,
       http_requests,
       pages_processed,
       records_received,
       records_inserted,
       records_updated,
       records_unchanged
  FROM fx_sync_log
 ORDER BY log_id DESC
 FETCH FIRST 2 ROWS ONLY;
