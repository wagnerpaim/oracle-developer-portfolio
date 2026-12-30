CREATE OR REPLACE PACKAGE BODY pkg_fx_integration AS

    ----------------------------------------------------------------
    -- Configuration
    ----------------------------------------------------------------

    c_base_url CONSTANT VARCHAR2(500) :=
        'https://www3.bcb.gov.br/sgspub/rest/odata/Valores';

    c_series_code CONSTANT PLS_INTEGER := 1;
    c_timeout     CONSTANT PLS_INTEGER := 30;


    ----------------------------------------------------------------
    -- REQUEST_RATES
    -- Execute the HTTP request and capture its response.
    ----------------------------------------------------------------

    PROCEDURE request_rates (
        p_limit       IN  PLS_INTEGER,
        p_response    OUT CLOB,
        p_http_status OUT NUMBER
    ) IS

        v_url VARCHAR2(4000);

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

        p_response := APEX_WEB_SERVICE.MAKE_REST_REQUEST(
            p_url              => v_url,
            p_http_method      => 'GET',
            p_transfer_timeout => c_timeout
        );

        p_http_status := APEX_WEB_SERVICE.G_STATUS_CODE;

    END request_rates;


    ----------------------------------------------------------------
    -- VALIDATE_HTTP_STATUS
    ----------------------------------------------------------------

    PROCEDURE validate_http_status (
        p_http_status IN NUMBER
    ) IS
    BEGIN

        IF NVL(p_http_status, 0) <> 200 THEN
            RAISE_APPLICATION_ERROR(
                -20002,
                'BCB API request failed. HTTP status: '
                || NVL(TO_CHAR(p_http_status), 'Unknown')
            );
        END IF;

    END validate_http_status;


    ----------------------------------------------------------------
    -- FETCH_RATES
    -- Public function for retrieving exchange rates.
    ----------------------------------------------------------------

    FUNCTION fetch_rates (
        p_limit IN PLS_INTEGER DEFAULT 5
    ) RETURN CLOB IS

        v_response    CLOB;
        v_http_status NUMBER;

    BEGIN

        request_rates(
            p_limit       => p_limit,
            p_response    => v_response,
            p_http_status => v_http_status
        );

        validate_http_status(v_http_status);

        RETURN v_response;

    END fetch_rates;


    ----------------------------------------------------------------
    -- VALIDATE_PAYLOAD
    ----------------------------------------------------------------

    FUNCTION validate_payload (
        p_response IN CLOB
    ) RETURN NUMBER IS

        v_json           JSON_OBJECT_T;
        v_values         JSON_ELEMENT_T;
        v_total          NUMBER;
        v_invalid        NUMBER;
        v_distinct_dates NUMBER;

    BEGIN

        IF p_response IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20006,
                'The API returned an empty response.'
            );
        END IF;

        v_json := JSON_OBJECT_T.parse(p_response);

        IF NOT v_json.has('value') THEN
            RAISE_APPLICATION_ERROR(
                -20007,
                'The JSON response does not contain the value property.'
            );
        END IF;

        v_values := v_json.get('value');

        IF v_values IS NULL OR NOT v_values.is_array() THEN
            RAISE_APPLICATION_ERROR(
                -20008,
                'The value property must be a JSON array.'
            );
        END IF;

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
               COUNT(
                   DISTINCT TO_DATE(
                       rate_date,
                       'FXYYYY-MM-DD'
                   )
               )
          INTO v_total,
               v_invalid,
               v_distinct_dates
          FROM JSON_TABLE(
               p_response,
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

        RETURN v_total;

    END validate_payload;


    ----------------------------------------------------------------
    -- ACQUIRE_SYNC_LOCK
    -- Prevent concurrent synchronization executions.
    ----------------------------------------------------------------

    PROCEDURE acquire_sync_lock IS

        v_control_id NUMBER;

        e_resource_busy EXCEPTION;
        PRAGMA EXCEPTION_INIT(e_resource_busy, -54);

    BEGIN

        SELECT control_id
          INTO v_control_id
          FROM fx_sync_control
         WHERE control_id = 1
           FOR UPDATE NOWAIT;

    EXCEPTION

        WHEN e_resource_busy THEN
            RAISE_APPLICATION_ERROR(
                -20009,
                'Another synchronization is already running.'
            );

    END acquire_sync_lock;


    ----------------------------------------------------------------
    -- MERGE_RATES
    -- Calculate statistics and synchronize the records.
    ----------------------------------------------------------------

    PROCEDURE merge_rates (
        p_response  IN  CLOB,
        p_inserted  OUT NUMBER,
        p_updated   OUT NUMBER,
        p_unchanged OUT NUMBER
    ) IS

        v_affected NUMBER;

    BEGIN

        -- Classify incoming records
        SELECT COUNT(
                   CASE
                       WHEN tgt.series_code IS NULL
                       THEN 1
                   END
               ),
               COUNT(
                   CASE
                       WHEN tgt.series_code IS NOT NULL
                        AND tgt.rate_value <> src.rate_value
                       THEN 1
                   END
               ),
               COUNT(
                   CASE
                       WHEN tgt.series_code IS NOT NULL
                        AND tgt.rate_value = src.rate_value
                       THEN 1
                   END
               )
          INTO p_inserted,
               p_updated,
               p_unchanged
          FROM JSON_TABLE(
               p_response,
               '$.value[*]'
               ERROR ON ERROR
               COLUMNS (
                   series_code NUMBER PATH '$.CodigoSerie',
                   rate_date   VARCHAR2(10) PATH '$.Data',
                   rate_value  NUMBER(18,8) PATH '$.Valor'
               )
          ) src
          LEFT JOIN fx_exchange_rate tgt
            ON tgt.series_code = src.series_code
           AND tgt.rate_date =
               TO_DATE(src.rate_date, 'FXYYYY-MM-DD');

        -- Synchronize records
        MERGE INTO fx_exchange_rate tgt
        USING (
            SELECT jt.series_code,
                   TO_DATE(
                       jt.rate_date,
                       'FXYYYY-MM-DD'
                   ) AS rate_date,
                   jt.rate_value
              FROM JSON_TABLE(
                   p_response,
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

        -- Verify consistency between statistics and DML
        IF v_affected <> p_inserted + p_updated THEN
            RAISE_APPLICATION_ERROR(
                -20010,
                'Synchronization statistics are inconsistent.'
            );
        END IF;

    END merge_rates;


    ----------------------------------------------------------------
    -- LOG_SUCCESS
    -- Success log belongs to the main transaction.
    ----------------------------------------------------------------

    PROCEDURE log_success (
        p_started_at  IN TIMESTAMP WITH TIME ZONE,
        p_http_status IN NUMBER,
        p_received    IN NUMBER,
        p_inserted    IN NUMBER,
        p_updated     IN NUMBER,
        p_unchanged   IN NUMBER
    ) IS
    BEGIN

        INSERT INTO fx_sync_log (
            started_at,
            finished_at,
            status,
            http_status,
            records_received,
            records_inserted,
            records_updated,
            records_unchanged
        ) VALUES (
            p_started_at,
            SYSTIMESTAMP,
            'SUCCESS',
            p_http_status,
            p_received,
            p_inserted,
            p_updated,
            p_unchanged
        );

    END log_success;


    ----------------------------------------------------------------
    -- LOG_ERROR
    -- Preserve error information in an autonomous transaction.
    ----------------------------------------------------------------

    PROCEDURE log_error (
        p_started_at    IN TIMESTAMP WITH TIME ZONE,
        p_http_status   IN NUMBER,
        p_received      IN NUMBER,
        p_error_message IN VARCHAR2
    ) IS

        PRAGMA AUTONOMOUS_TRANSACTION;

    BEGIN

        INSERT INTO fx_sync_log (
            started_at,
            finished_at,
            status,
            http_status,
            records_received,
            records_inserted,
            records_updated,
            records_unchanged,
            error_message
        ) VALUES (
            p_started_at,
            SYSTIMESTAMP,
            'ERROR',
            p_http_status,
            p_received,
            0,
            0,
            0,
            p_error_message
        );

        COMMIT;

    EXCEPTION

        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;

    END log_error;


    ----------------------------------------------------------------
    -- SYNC_RATES
    -- Orchestrate the entire synchronization process.
    ----------------------------------------------------------------

    PROCEDURE sync_rates (
        p_limit IN PLS_INTEGER DEFAULT 5
    ) IS

        v_started_at    TIMESTAMP WITH TIME ZONE := SYSTIMESTAMP;
        v_response      CLOB;
        v_http_status   NUMBER;
        v_received      NUMBER := 0;
        v_inserted      NUMBER := 0;
        v_updated       NUMBER := 0;
        v_unchanged     NUMBER := 0;
        v_error_message VARCHAR2(4000);

    BEGIN

        SAVEPOINT fx_sync_start;

        acquire_sync_lock;

        request_rates(
            p_limit       => p_limit,
            p_response    => v_response,
            p_http_status => v_http_status
        );

        validate_http_status(v_http_status);

        v_received := validate_payload(v_response);

        merge_rates(
            p_response  => v_response,
            p_inserted  => v_inserted,
            p_updated   => v_updated,
            p_unchanged => v_unchanged
        );

        IF v_received <>
           v_inserted + v_updated + v_unchanged THEN

            RAISE_APPLICATION_ERROR(
                -20011,
                'Received record count is inconsistent.'
            );

        END IF;

        log_success(
            p_started_at  => v_started_at,
            p_http_status => v_http_status,
            p_received    => v_received,
            p_inserted    => v_inserted,
            p_updated     => v_updated,
            p_unchanged   => v_unchanged
        );

        DBMS_OUTPUT.PUT_LINE('Synchronization successful.');
        DBMS_OUTPUT.PUT_LINE('Records received: ' || v_received);
        DBMS_OUTPUT.PUT_LINE('Records inserted: ' || v_inserted);
        DBMS_OUTPUT.PUT_LINE('Records updated: ' || v_updated);
        DBMS_OUTPUT.PUT_LINE('Records unchanged: ' || v_unchanged);

    EXCEPTION

        WHEN OTHERS THEN

            v_error_message := SUBSTR(
                SQLERRM || CHR(10)
                || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                1,
                1000
            );

            ROLLBACK TO fx_sync_start;

            BEGIN

                log_error(
                    p_started_at    => v_started_at,
                    p_http_status   => v_http_status,
                    p_received      => v_received,
                    p_error_message => v_error_message
                );

            EXCEPTION

                WHEN OTHERS THEN
                    DBMS_OUTPUT.PUT_LINE(
                        'Unable to persist error log: ' || SQLERRM
                    );

            END;

            RAISE;

    END sync_rates;

END pkg_fx_integration;
/