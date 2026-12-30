CREATE OR REPLACE PACKAGE BODY pkg_fx_integration AS

    c_base_url CONSTANT VARCHAR2(500) :=
        'https://www3.bcb.gov.br/sgspub/rest/odata/Valores';

    c_series_code CONSTANT PLS_INTEGER := 1;

    c_timeout CONSTANT PLS_INTEGER := 30;


    -- Retrieve exchange rates from the BCB API
    FUNCTION fetch_rates (
        p_limit IN PLS_INTEGER DEFAULT 5
    ) RETURN CLOB IS

        v_url      VARCHAR2(4000);
        v_response CLOB;
        v_status   NUMBER;

    BEGIN

        IF p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 1000 THEN
            RAISE_APPLICATION_ERROR(
                -20001,
                'Record limit must be between 1 and 1000.'
            );
        END IF;

        v_url := c_base_url
              || '?$filter=CodigoSerie%20in%20('
              || c_series_code || ')'
              || CHR(38) || '$format=json'
              || CHR(38) || '$orderby=Data%20desc'
              || CHR(38) || '$top=' || p_limit;

        v_response := APEX_WEB_SERVICE.MAKE_REST_REQUEST(
            p_url              => v_url,
            p_http_method      => 'GET',
            p_transfer_timeout => c_timeout
        );

        v_status := APEX_WEB_SERVICE.G_STATUS_CODE;

        IF NVL(v_status, 0) <> 200 THEN
            RAISE_APPLICATION_ERROR(
                -20002,
                'BCB API request failed. HTTP status: '
                || NVL(TO_CHAR(v_status), 'Unknown')
            );
        END IF;

        RETURN v_response;

    END fetch_rates;


    -- Synchronize exchange rates
    PROCEDURE sync_rates (
        p_limit IN PLS_INTEGER DEFAULT 5
    ) IS

        v_response       CLOB;
        v_total          NUMBER;
        v_invalid        NUMBER;
        v_distinct_dates NUMBER;
        v_affected       NUMBER;

    BEGIN

        -- Retrieve data from the external API
        v_response := fetch_rates(
            p_limit => p_limit
        );

        -- Validate the received records
        SELECT COUNT(*),
               COUNT(
                   CASE
                       WHEN series_code IS NULL
                         OR series_code <> c_series_code
                         OR rate_date IS NULL
                         OR rate_value IS NULL
                         OR rate_value <= 0
                       THEN 1
                   END
               ),
               COUNT(DISTINCT rate_date)
          INTO v_total,
               v_invalid,
               v_distinct_dates
          FROM JSON_TABLE(
               v_response,
               '$.value[*]'
               ERROR ON ERROR
               COLUMNS (
                   series_code NUMBER PATH '$.CodigoSerie',
                   rate_date   VARCHAR2(10) PATH '$.Data',
                   rate_value  NUMBER(18,8) PATH '$.Valor'
               )
          );

        IF v_total = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20003,
                'The API returned no exchange rates.'
            );
        END IF;

        IF v_invalid > 0 THEN
            RAISE_APPLICATION_ERROR(
                -20004,
                'The API returned invalid exchange rates.'
            );
        END IF;

        IF v_total <> v_distinct_dates THEN
            RAISE_APPLICATION_ERROR(
                -20005,
                'The API returned duplicate exchange rate dates.'
            );
        END IF;

        -- Synchronize records using a set-based MERGE
        MERGE INTO fx_exchange_rate tgt
        USING (
            SELECT jt.series_code,
                   TO_DATE(
                       jt.rate_date,
                       'FXYYYY-MM-DD'
                   ) AS rate_date,
                   jt.rate_value
              FROM JSON_TABLE(
                   v_response,
                   '$.value[*]'
                   ERROR ON ERROR
                   COLUMNS (
                       series_code NUMBER PATH '$.CodigoSerie',
                       rate_date   VARCHAR2(10) PATH '$.Data',
                       rate_value  NUMBER(18,8) PATH '$.Valor'
                   )
              ) jt
        ) src
        ON (
               tgt.series_code = src.series_code
           AND tgt.rate_date = src.rate_date
        )

        WHEN MATCHED THEN
            UPDATE SET
                tgt.rate_value = src.rate_value,
                tgt.updated_at = SYSTIMESTAMP
            WHERE tgt.rate_value <> src.rate_value

        WHEN NOT MATCHED THEN
            INSERT (
                series_code,
                rate_date,
                rate_value
            )
            VALUES (
                src.series_code,
                src.rate_date,
                src.rate_value
            );

        v_affected := SQL%ROWCOUNT;

        DBMS_OUTPUT.PUT_LINE(
            'Records received: ' || v_total
        );

        DBMS_OUTPUT.PUT_LINE(
            'Records affected: ' || v_affected
        );

    END sync_rates;

END pkg_fx_integration;
/