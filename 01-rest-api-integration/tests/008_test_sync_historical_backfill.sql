SET SERVEROUTPUT ON

SELECT COUNT(*) AS records_before
  FROM fx_exchange_rate;

BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    pkg_fx_integration.sync_period(
        p_from_date => DATE '2026-12-01',
        p_to_date   => DATE '2026-12-22',
        p_page_size => 5
    );

    COMMIT;

END;
/

SELECT COUNT(*) AS records_after,
       MIN(rate_date) AS first_rate_date,
       MAX(rate_date) AS last_rate_date
  FROM fx_exchange_rate;

SELECT log_id,
       status,
       http_status,
       records_received,
       records_inserted,
       records_updated,
       records_unchanged
  FROM fx_sync_log
 ORDER BY log_id DESC
 FETCH FIRST 2 ROWS ONLY;