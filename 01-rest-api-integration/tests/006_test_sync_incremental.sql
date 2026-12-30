-- Live integration test: incremental window with the default page size.
-- Run in a dedicated SQLcl session, without pending unrelated changes.

SET SERVEROUTPUT ON

BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    pkg_fx_integration.sync_incremental;

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

SELECT COUNT(*) AS total_records,
       MIN(rate_date) AS first_rate_date,
       MAX(rate_date) AS last_rate_date
  FROM fx_exchange_rate
 WHERE series_code = 1;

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
