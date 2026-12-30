CREATE OR REPLACE PACKAGE BODY pkg_fx_integration AS

    ----------------------------------------------------------------
    -- Configuration
    ----------------------------------------------------------------

    c_base_url CONSTANT VARCHAR2(500) :=
        'https://www3.bcb.gov.br/sgspub/rest/odata/Valores';

    c_timeout CONSTANT PLS_INTEGER := 30;


    ----------------------------------------------------------------
    -- GET_SERIES_CONFIG
    -- Reject invalid, unregistered, or disabled currency series.
    ----------------------------------------------------------------

    FUNCTION get_series_config (
        p_series_code IN NUMBER
    ) RETURN fx_currency_series%ROWTYPE IS

        v_config fx_currency_series%ROWTYPE;

    BEGIN

        IF p_series_code IS NULL
           OR p_series_code <= 0
           OR p_series_code <> TRUNC(p_series_code)
           OR p_series_code > 9999999999 THEN

            RAISE_APPLICATION_ERROR(
                -20017,
                'Series code must be a positive integer of up to 10 digits.'
            );

        END IF;

        SELECT *
          INTO v_config
          FROM fx_currency_series
         WHERE series_code = p_series_code;

        IF v_config.is_active <> 'Y' THEN
            RAISE_APPLICATION_ERROR(
                -20019,
                'Currency series is inactive: ' || p_series_code
            );
        END IF;

        RETURN v_config;

    EXCEPTION

        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20018,
                'Currency series is not registered: ' || p_series_code
            );

    END get_series_config;


    ----------------------------------------------------------------
    -- REQUEST_RATES
    -- Execute the HTTP request and capture its response.
    ----------------------------------------------------------------

    PROCEDURE request_rates (
        p_series_code IN  NUMBER,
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
              || TO_CHAR(p_series_code, 'FM9999999990') || ')'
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
    -- REQUEST_PERIOD_PAGE
    -- Retrieve one page in ascending, deterministic date order.
    -- The range and page size are validated by RUN_SYNC.
    ----------------------------------------------------------------

    PROCEDURE request_period_page (
        p_series_code IN  NUMBER,
        p_from_date   IN  DATE,
        p_to_date     IN  DATE,
        p_page_size   IN  PLS_INTEGER,
        p_skip        IN  PLS_INTEGER,
        p_response    OUT CLOB,
        p_http_status OUT NUMBER
    ) IS

        v_url VARCHAR2(4000);

    BEGIN

        v_url := c_base_url
              || '?$filter=CodigoSerie%20in%20('
              || TO_CHAR(p_series_code, 'FM9999999990') || ')'
              || '%20and%20Data%20ge%20'
              || TO_CHAR(p_from_date, 'YYYY-MM-DD')
              || '%20and%20Data%20le%20'
              || TO_CHAR(p_to_date, 'YYYY-MM-DD')
              || CHR(38) || '$format=json'
              || CHR(38) || '$orderby=Data%20asc'
              || CHR(38) || '$top=' || p_page_size
              || CHR(38) || '$skip=' || p_skip;

        p_response := APEX_WEB_SERVICE.MAKE_REST_REQUEST(
            p_url              => v_url,
            p_http_method      => 'GET',
            p_transfer_timeout => c_timeout
        );

        p_http_status := APEX_WEB_SERVICE.G_STATUS_CODE;

    END request_period_page;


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
        p_limit       IN PLS_INTEGER DEFAULT 5,
        p_series_code IN NUMBER DEFAULT 1
    ) RETURN CLOB IS

        v_config      fx_currency_series%ROWTYPE;
        v_response    CLOB;
        v_http_status NUMBER;

    BEGIN

        v_config := get_series_config(p_series_code);

        request_rates(
            p_series_code => v_config.series_code,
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
        p_response    IN CLOB,
        p_series_code IN NUMBER,
        p_allow_empty IN BOOLEAN DEFAULT FALSE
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

        -- Offset pagination was verified against the BCB endpoint.
        -- Fail explicitly if the service changes to continuation links.
        IF p_allow_empty AND v_json.has('@odata.nextLink') THEN
            RAISE_APPLICATION_ERROR(
                -20015,
                'Unexpected OData continuation link. Review pagination.'
            );
        END IF;

        SELECT COUNT(*),
               COUNT(
                   CASE
                       WHEN series_code IS NULL
                         OR series_code <> p_series_code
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

        IF v_total = 0 AND NOT p_allow_empty THEN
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
    -- VALIDATE_PERIOD_PAGE
    -- Reject dates outside the requested interval, unexpected page
    -- sizes, and duplicate or out-of-order dates across pages.
    ----------------------------------------------------------------

    PROCEDURE validate_period_page (
        p_response      IN  CLOB,
        p_from_date     IN  DATE,
        p_to_date       IN  DATE,
        p_page_count    IN  NUMBER,
        p_page_size     IN  PLS_INTEGER,
        p_previous_date IN  DATE,
        p_last_date     OUT DATE
    ) IS

        v_first_date DATE;
        v_last_date  DATE;
        v_bad_order  NUMBER;

    BEGIN

        IF p_page_count > p_page_size THEN
            RAISE_APPLICATION_ERROR(
                -20013,
                'The API returned more records than the page size.'
            );
        END IF;

        SELECT MIN(rate_date),
               MAX(rate_date),
               COUNT(
                   CASE
                       WHEN previous_date IS NOT NULL
                        AND rate_date <= previous_date
                       THEN 1
                   END
               )
          INTO v_first_date,
               v_last_date,
               v_bad_order
          FROM (
              SELECT rate_date,
                     LAG(rate_date) OVER (
                         ORDER BY row_position
                     ) AS previous_date
                FROM (
                    SELECT jt.row_position,
                           TO_DATE(
                               jt.rate_date,
                               'FXYYYY-MM-DD'
                           ) AS rate_date
                      FROM JSON_TABLE(
                           p_response,
                           '$.value[*]'
                           ERROR ON ERROR
                           COLUMNS (
                               row_position FOR ORDINALITY,
                               rate_date VARCHAR2(10) PATH '$.Data'
                           )
                      ) jt
                )
          );

        IF v_first_date < p_from_date
           OR v_last_date > p_to_date THEN

            RAISE_APPLICATION_ERROR(
                -20014,
                'The API returned dates outside the requested period.'
            );

        END IF;

        IF v_bad_order > 0
           OR (p_previous_date IS NOT NULL
               AND v_first_date <= p_previous_date) THEN

            RAISE_APPLICATION_ERROR(
                -20016,
                'The API returned duplicate or out-of-order page dates.'
            );

        END IF;

        p_last_date := v_last_date;

    END validate_period_page;


    ----------------------------------------------------------------
    -- RELEASE_RESPONSE
    -- Avoid accumulating temporary LOBs during multi-page requests.
    ----------------------------------------------------------------

    PROCEDURE release_response (
        p_response IN OUT CLOB
    ) IS
    BEGIN

        IF p_response IS NOT NULL THEN
            IF DBMS_LOB.ISTEMPORARY(p_response) = 1 THEN
                DBMS_LOB.FREETEMPORARY(p_response);
            END IF;
        END IF;

        p_response := NULL;

    END release_response;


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
    -- WRITE_LOG
    -- Write a complete audit record in the calling transaction.
    ----------------------------------------------------------------

    PROCEDURE write_log (
        p_log IN fx_sync_log%ROWTYPE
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
            records_unchanged,
            error_message,
            series_code,
            sync_mode,
            requested_from_date,
            requested_to_date,
            execution_source,
            http_requests,
            pages_processed
        ) VALUES (
            p_log.started_at,
            SYSTIMESTAMP,
            p_log.status,
            p_log.http_status,
            p_log.records_received,
            p_log.records_inserted,
            p_log.records_updated,
            p_log.records_unchanged,
            p_log.error_message,
            p_log.series_code,
            p_log.sync_mode,
            p_log.requested_from_date,
            p_log.requested_to_date,
            p_log.execution_source,
            p_log.http_requests,
            p_log.pages_processed
        );

    END write_log;


    ----------------------------------------------------------------
    -- LOG_ERROR
    -- Preserve error information in an autonomous transaction.
    ----------------------------------------------------------------

    PROCEDURE log_error (
        p_log IN fx_sync_log%ROWTYPE
    ) IS

        PRAGMA AUTONOMOUS_TRANSACTION;

    BEGIN

        write_log(p_log);

        COMMIT;

    EXCEPTION

        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;

    END log_error;


    ----------------------------------------------------------------
    -- RUN_SYNC
    -- One configured series per transaction.
    -- The global control lock and caller-owned commit are preserved.
    ----------------------------------------------------------------

    PROCEDURE run_sync (
        p_mode             IN VARCHAR2,
        p_limit            IN PLS_INTEGER,
        p_series_code      IN NUMBER,
        p_execution_source IN VARCHAR2,
        p_from_date        IN DATE DEFAULT NULL,
        p_to_date          IN DATE DEFAULT NULL
    ) IS

        v_log            fx_sync_log%ROWTYPE;
        v_config         fx_currency_series%ROWTYPE;
        v_response       CLOB;
        v_last_stored    DATE;
        v_previous_date  DATE;
        v_page_last_date DATE;

        v_skip           PLS_INTEGER := 0;
        v_page_count     NUMBER;
        v_page_inserted  NUMBER;
        v_page_updated   NUMBER;
        v_page_unchanged NUMBER;

    BEGIN

        SAVEPOINT fx_sync_start;

        v_log.started_at := SYSTIMESTAMP;
        v_log.series_code := p_series_code;
        v_log.sync_mode := p_mode;
        v_log.records_received := 0;
        v_log.records_inserted := 0;
        v_log.records_updated := 0;
        v_log.records_unchanged := 0;
        v_log.http_requests := 0;
        v_log.pages_processed := 0;

        -- Retain the supplied period even when validation fails.
        IF p_mode = 'PERIOD' THEN
            v_log.requested_from_date := TRUNC(p_from_date);
            v_log.requested_to_date   := TRUNC(p_to_date);
        END IF;

        IF p_execution_source IS NULL
           OR UPPER(TRIM(p_execution_source)) IS NULL
           OR UPPER(TRIM(p_execution_source)) NOT IN ('MANUAL', 'SCHEDULED') THEN

            RAISE_APPLICATION_ERROR(
                -20020,
                'Execution source must be MANUAL or SCHEDULED.'
            );

        END IF;

        v_log.execution_source := UPPER(TRIM(p_execution_source));

        acquire_sync_lock;

        -- Read one configuration snapshot for the entire synchronization.
        v_config := get_series_config(p_series_code);

        IF p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 1000 THEN
            IF p_mode = 'LATEST' THEN
                RAISE_APPLICATION_ERROR(
                    -20001,
                    'Record limit must be between 1 and 1000.'
                );
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20001,
                    'Page size must be between 1 and 1000.'
                );
            END IF;
        END IF;

        IF p_mode = 'LATEST' THEN

            -- Count the HTTP attempt even if the transport fails.
            v_log.http_requests := v_log.http_requests + 1;
            v_log.http_status := NULL;

            request_rates(
                p_series_code => v_config.series_code,
                p_limit       => p_limit,
                p_response    => v_response,
                p_http_status => v_log.http_status
            );

            validate_http_status(v_log.http_status);

            v_log.records_received := validate_payload(
                p_response    => v_response,
                p_series_code => v_config.series_code
            );

            merge_rates(
                p_response  => v_response,
                p_inserted  => v_log.records_inserted,
                p_updated   => v_log.records_updated,
                p_unchanged => v_log.records_unchanged
            );

            v_log.pages_processed := 1;

            release_response(v_response);

        ELSE

            IF p_mode = 'INCREMENTAL' THEN

                -- Each series has its own independent high-water mark.
                SELECT MAX(rate_date)
                  INTO v_last_stored
                  FROM fx_exchange_rate
                 WHERE series_code = v_config.series_code;

                -- Explicit BCB business time zone, already tested.
                SELECT TRUNC(
                           CAST(
                               (SYSTIMESTAMP AT TIME ZONE 'America/Sao_Paulo')
                               AS DATE
                           )
                       )
                  INTO v_log.requested_to_date
                  FROM dual;

                IF v_last_stored IS NULL THEN
                    -- Initial load includes the current calendar day.
                    v_log.requested_from_date :=
                        v_log.requested_to_date - (v_config.initial_load_days - 1);
                ELSE
                    v_log.requested_from_date :=
                        v_last_stored - v_config.lookback_days;
                END IF;

            END IF;

            IF v_log.requested_from_date IS NULL
               OR v_log.requested_to_date IS NULL
               OR v_log.requested_from_date > v_log.requested_to_date THEN

                RAISE_APPLICATION_ERROR(
                    -20012,
                    'A valid start and end date are required.'
                );

            END IF;

            LOOP

                -- Clear the last status and count each new HTTP attempt.
                v_log.http_status := NULL;
                v_log.http_requests := v_log.http_requests + 1;

                request_period_page(
                    p_series_code => v_config.series_code,
                    p_from_date   => v_log.requested_from_date,
                    p_to_date     => v_log.requested_to_date,
                    p_page_size   => p_limit,
                    p_skip        => v_skip,
                    p_response    => v_response,
                    p_http_status => v_log.http_status
                );

                validate_http_status(v_log.http_status);

                v_page_count := validate_payload(
                    p_response    => v_response,
                    p_series_code => v_config.series_code,
                    p_allow_empty => TRUE
                );

                -- Only a valid empty array ends offset pagination.
                IF v_page_count = 0 THEN
                    release_response(v_response);
                    EXIT;
                END IF;

                v_log.records_received :=
                    v_log.records_received + v_page_count;

                validate_period_page(
                    p_response      => v_response,
                    p_from_date     => v_log.requested_from_date,
                    p_to_date       => v_log.requested_to_date,
                    p_page_count    => v_page_count,
                    p_page_size     => p_limit,
                    p_previous_date => v_previous_date,
                    p_last_date     => v_page_last_date
                );

                merge_rates(
                    p_response  => v_response,
                    p_inserted  => v_page_inserted,
                    p_updated   => v_page_updated,
                    p_unchanged => v_page_unchanged
                );

                IF v_page_count <>
                   v_page_inserted + v_page_updated + v_page_unchanged THEN

                    RAISE_APPLICATION_ERROR(
                        -20011,
                        'Received page record count is inconsistent.'
                    );

                END IF;

                v_log.records_inserted :=
                    v_log.records_inserted + v_page_inserted;
                v_log.records_updated :=
                    v_log.records_updated + v_page_updated;
                v_log.records_unchanged :=
                    v_log.records_unchanged + v_page_unchanged;
                v_log.pages_processed := v_log.pages_processed + 1;

                -- Advance by the actual number of returned records.
                v_skip := v_skip + v_page_count;
                v_previous_date := v_page_last_date;

                release_response(v_response);

            END LOOP;

        END IF;

        IF v_log.records_received <>
           v_log.records_inserted
           + v_log.records_updated
           + v_log.records_unchanged THEN

            RAISE_APPLICATION_ERROR(
                -20011,
                'Received record count is inconsistent.'
            );

        END IF;

        v_log.status := 'SUCCESS';

        -- One success log for the entire series synchronization.
        write_log(v_log);

        DBMS_OUTPUT.PUT_LINE('Synchronization successful.');
        DBMS_OUTPUT.PUT_LINE(
            'Series: ' || v_config.series_code || ' ('
            || v_config.base_currency || '/'
            || v_config.quote_currency || ')'
        );
        DBMS_OUTPUT.PUT_LINE('Mode: ' || p_mode);

        IF p_mode <> 'LATEST' THEN
            DBMS_OUTPUT.PUT_LINE(
                'Period: ' || TO_CHAR(v_log.requested_from_date, 'YYYY-MM-DD')
                || ' to ' || TO_CHAR(v_log.requested_to_date, 'YYYY-MM-DD')
            );
        END IF;

        DBMS_OUTPUT.PUT_LINE('HTTP requests: ' || v_log.http_requests);
        DBMS_OUTPUT.PUT_LINE('Nonempty pages: ' || v_log.pages_processed);
        DBMS_OUTPUT.PUT_LINE('Records received: ' || v_log.records_received);
        DBMS_OUTPUT.PUT_LINE('Records inserted: ' || v_log.records_inserted);
        DBMS_OUTPUT.PUT_LINE('Records updated: ' || v_log.records_updated);
        DBMS_OUTPUT.PUT_LINE('Records unchanged: ' || v_log.records_unchanged);

    EXCEPTION

        WHEN OTHERS THEN

            v_log.error_message := SUBSTR(
                SQLERRM || CHR(10)
                || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                1,
                1000
            );

            ROLLBACK TO fx_sync_start;

            -- DML from this synchronization was rolled back. Keep the
            -- request/page attempt metrics, but not successful DML counts.
            v_log.status := 'ERROR';
            v_log.records_inserted := 0;
            v_log.records_updated := 0;
            v_log.records_unchanged := 0;

            -- LOB cleanup must not replace the original exception.
            BEGIN
                release_response(v_response);
            EXCEPTION
                WHEN OTHERS THEN
                    NULL;
            END;

            BEGIN

                log_error(v_log);

            EXCEPTION

                WHEN OTHERS THEN
                    DBMS_OUTPUT.PUT_LINE(
                        'Unable to persist error log: ' || SQLERRM
                    );

            END;

            RAISE;

    END run_sync;


    ----------------------------------------------------------------
    -- SYNC_RATES
    -- Backward-compatible entry point; USD remains the default.
    ----------------------------------------------------------------

    PROCEDURE sync_rates (
        p_limit            IN PLS_INTEGER DEFAULT 5,
        p_series_code      IN NUMBER DEFAULT 1,
        p_execution_source IN VARCHAR2 DEFAULT 'MANUAL'
    ) IS
    BEGIN

        run_sync(
            p_mode             => 'LATEST',
            p_limit            => p_limit,
            p_series_code      => p_series_code,
            p_execution_source => p_execution_source
        );

    END sync_rates;


    ----------------------------------------------------------------
    -- SYNC_PERIOD
    -- Synchronize a caller-supplied inclusive date interval.
    ----------------------------------------------------------------

    PROCEDURE sync_period (
        p_from_date        IN DATE,
        p_to_date          IN DATE,
        p_page_size        IN PLS_INTEGER DEFAULT 100,
        p_series_code      IN NUMBER DEFAULT 1,
        p_execution_source IN VARCHAR2 DEFAULT 'MANUAL'
    ) IS
    BEGIN

        run_sync(
            p_mode             => 'PERIOD',
            p_limit            => p_page_size,
            p_series_code      => p_series_code,
            p_execution_source => p_execution_source,
            p_from_date        => p_from_date,
            p_to_date          => p_to_date
        );

    END sync_period;


    ----------------------------------------------------------------
    -- SYNC_INCREMENTAL
    -- Resolve the interval using the selected series configuration.
    ----------------------------------------------------------------

    PROCEDURE sync_incremental (
        p_page_size        IN PLS_INTEGER DEFAULT 100,
        p_series_code      IN NUMBER DEFAULT 1,
        p_execution_source IN VARCHAR2 DEFAULT 'MANUAL'
    ) IS
    BEGIN

        run_sync(
            p_mode             => 'INCREMENTAL',
            p_limit            => p_page_size,
            p_series_code      => p_series_code,
            p_execution_source => p_execution_source
        );

    END sync_incremental;

END pkg_fx_integration;
/
