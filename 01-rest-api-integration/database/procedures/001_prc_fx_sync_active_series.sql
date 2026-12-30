CREATE OR REPLACE PROCEDURE prc_fx_sync_active_series (
    p_execution_source IN VARCHAR2 DEFAULT 'MANUAL'
) AUTHID DEFINER AS

    v_success_count NUMBER := 0;
    v_error_count   NUMBER := 0;
    v_error_message VARCHAR2(4000);

BEGIN

    -- Establish the APEX workspace context.
    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    -- Process all active currency series.
    FOR rec IN (
        SELECT series_code,
               base_currency,
               quote_currency
          FROM fx_currency_series
         WHERE is_active = 'Y'
         ORDER BY series_code
    ) LOOP

        BEGIN

            DBMS_OUTPUT.PUT_LINE(
                'Processing: '
                || rec.base_currency
                || '/'
                || rec.quote_currency
            );

            pkg_fx_integration.sync_incremental(
                p_series_code      => rec.series_code,
                p_execution_source => p_execution_source
            );

            COMMIT;

            v_success_count := v_success_count + 1;

        EXCEPTION

            WHEN OTHERS THEN

                v_error_message := SQLERRM;

                ROLLBACK;

                v_error_count := v_error_count + 1;

                DBMS_OUTPUT.PUT_LINE(
                    'Series '
                    || rec.series_code
                    || ' failed: '
                    || v_error_message
                );

        END;

    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--- Execution summary ---');

    DBMS_OUTPUT.PUT_LINE(
        'Successful series: ' || v_success_count
    );

    DBMS_OUTPUT.PUT_LINE(
        'Failed series: ' || v_error_count
    );

    IF v_error_count > 0 THEN

        RAISE_APPLICATION_ERROR(
            -20021,
            'One or more currency series failed. See FX_SYNC_LOG.'
        );

    END IF;

END prc_fx_sync_active_series;
/