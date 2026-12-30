SET SERVEROUTPUT ON

BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    pkg_fx_integration.sync_rates(
        p_limit => 5
    );

    COMMIT;

END;
/

SELECT series_code,
       rate_date,
       rate_value,
       created_at,
       updated_at
  FROM fx_exchange_rate
 ORDER BY rate_date DESC;

SELECT COUNT(*) AS total_records
  FROM fx_exchange_rate;