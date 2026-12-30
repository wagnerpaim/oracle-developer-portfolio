ALTER TABLE fx_sync_log ADD (

    series_code          NUMBER,
    sync_mode            VARCHAR2(11 CHAR),
    requested_from_date  DATE,
    requested_to_date    DATE,
    execution_source     VARCHAR2(10 CHAR),
    http_requests        NUMBER,
    pages_processed      NUMBER

);


ALTER TABLE fx_sync_log
    ADD CONSTRAINT ck_fx_sync_log_mode
        CHECK (
            sync_mode IN (
                'LATEST',
                'PERIOD',
                'INCREMENTAL'
            )
        );


ALTER TABLE fx_sync_log
    ADD CONSTRAINT ck_fx_sync_log_source
        CHECK (
            execution_source IN (
                'MANUAL',
                'SCHEDULED'
            )
        );


ALTER TABLE fx_sync_log
    ADD CONSTRAINT ck_fx_sync_log_counters
        CHECK (
            records_received >= 0
            AND records_inserted >= 0
            AND records_updated >= 0
            AND records_unchanged >= 0
            AND http_requests >= 0
            AND pages_processed >= 0
        );


ALTER TABLE fx_sync_log
    ADD CONSTRAINT ck_fx_sync_log_totals
        CHECK (
            status <> 'SUCCESS'
            OR records_received =
                 records_inserted
               + records_updated
               + records_unchanged
        );