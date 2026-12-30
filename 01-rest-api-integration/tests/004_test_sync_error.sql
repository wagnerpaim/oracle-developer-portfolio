SET SERVEROUTPUT ON

BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    BEGIN

        pkg_fx_integration.sync_rates(
            p_limit => 0
        );

        RAISE_APPLICATION_ERROR(
            -20999,
            'TEST FAILED: Expected validation error.'
        );

    EXCEPTION

        WHEN OTHERS THEN

            IF SQLCODE = -20001 THEN

                DBMS_OUTPUT.PUT_LINE(
                    'TEST PASSED: Invalid parameter rejected.'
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
       error_message
  FROM fx_sync_log
 ORDER BY log_id DESC;

SELECT COUNT(*) AS total_records
  FROM fx_exchange_rate;