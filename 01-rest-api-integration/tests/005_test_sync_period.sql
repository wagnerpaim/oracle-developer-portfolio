-- Live integration test: the five rates observed on 2026-12-30.
-- Run in a dedicated SQLcl session, without pending unrelated changes.

SET SERVEROUTPUT ON

DECLARE
    v_total NUMBER;
BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    pkg_fx_integration.sync_period(
        p_from_date => DATE '2026-12-23',
        p_to_date   => DATE '2026-12-30',
        p_page_size => 2
    );

    SELECT COUNT(*)
      INTO v_total
      FROM fx_exchange_rate
     WHERE series_code = 1
       AND rate_date BETWEEN DATE '2026-12-23' AND DATE '2026-12-30';

    IF v_total <> 5 THEN
        RAISE_APPLICATION_ERROR(
            -20991,
            'TEST FAILED: Expected five stored rates for the observed period.'
        );
    END IF;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('TEST PASSED: Period synchronization.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

SELECT series_code,
       rate_date,
       rate_value,
       created_at,
       updated_at
  FROM fx_exchange_rate
 WHERE series_code = 1
   AND rate_date BETWEEN DATE '2026-12-23' AND DATE '2026-12-30'
 ORDER BY rate_date;

SELECT log_id,
       status,
       http_status,
       records_received,
       records_inserted,
       records_updated,
       records_unchanged
  FROM fx_sync_log
 ORDER BY log_id DESC
 FETCH FIRST 3 ROWS ONLY;
