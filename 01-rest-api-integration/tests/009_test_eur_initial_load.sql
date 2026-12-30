-- First EUR synchronization exercises the configured initial load.
-- Subsequent executions exercise EUR's independent incremental window.
-- Run in a dedicated SQLcl session without concurrent integration tests.

SET SERVEROUTPUT ON

DECLARE
    v_usd_before   NUMBER;
    v_usd_after    NUMBER;
    v_eur_before   NUMBER;
    v_eur_after    NUMBER;
    v_initial_days NUMBER;
    v_log          fx_sync_log%ROWTYPE;
BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    SELECT COUNT(*)
      INTO v_usd_before
      FROM fx_exchange_rate
     WHERE series_code = 1;

    SELECT COUNT(*)
      INTO v_eur_before
      FROM fx_exchange_rate
     WHERE series_code = 21619;

    SELECT initial_load_days
      INTO v_initial_days
      FROM fx_currency_series
     WHERE series_code = 21619;

    DBMS_OUTPUT.PUT_LINE('EUR records before: ' || v_eur_before);

    pkg_fx_integration.sync_incremental(
        p_page_size   => 20,
        p_series_code => 21619
    );

    SELECT COUNT(*)
      INTO v_usd_after
      FROM fx_exchange_rate
     WHERE series_code = 1;

    SELECT COUNT(*)
      INTO v_eur_after
      FROM fx_exchange_rate
     WHERE series_code = 21619;

    SELECT *
      INTO v_log
      FROM fx_sync_log
     WHERE series_code = 21619
       AND sync_mode = 'INCREMENTAL'
       AND status = 'SUCCESS'
     ORDER BY log_id DESC
     FETCH FIRST 1 ROW ONLY;

    IF v_usd_before <> v_usd_after
       OR v_eur_after = 0
       OR v_log.execution_source IS NULL
       OR v_log.execution_source <> 'MANUAL'
       OR v_log.requested_from_date IS NULL
       OR v_log.requested_to_date IS NULL
       OR v_log.http_requests IS NULL
       OR v_log.http_requests < 1
       OR v_log.pages_processed IS NULL THEN

        RAISE_APPLICATION_ERROR(
            -20993,
            'TEST FAILED: Series isolation or audit metadata is inconsistent.'
        );

    END IF;

    IF v_eur_before = 0 THEN

        IF v_log.requested_to_date - v_log.requested_from_date + 1
             <> v_initial_days
           OR v_log.records_received = 0
           OR v_log.records_inserted <> v_log.records_received
           OR v_eur_after <> v_log.records_inserted THEN

            RAISE_APPLICATION_ERROR(
                -20994,
                'TEST FAILED: Initial EUR load is inconsistent.'
            );

        END IF;

        DBMS_OUTPUT.PUT_LINE('Initial EUR window validated.');

    ELSE

        DBMS_OUTPUT.PUT_LINE('EUR already stored; incremental path exercised.');

    END IF;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('TEST PASSED: EUR synchronization and audit.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

SELECT s.series_code,
       s.base_currency,
       s.quote_currency,
       COUNT(r.rate_date) AS total_records,
       MIN(r.rate_date) AS first_rate_date,
       MAX(r.rate_date) AS last_rate_date
  FROM fx_currency_series s
  LEFT JOIN fx_exchange_rate r
    ON r.series_code = s.series_code
 GROUP BY s.series_code, s.base_currency, s.quote_currency
 ORDER BY s.series_code;

SELECT log_id,
       series_code,
       sync_mode,
       execution_source,
       status,
       requested_from_date,
       requested_to_date,
       http_requests,
       pages_processed,
       records_received,
       records_inserted,
       records_updated,
       records_unchanged
  FROM fx_sync_log
 ORDER BY log_id DESC
 FETCH FIRST 2 ROWS ONLY;
