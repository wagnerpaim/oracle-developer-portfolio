CREATE TABLE fx_sync_log (
    log_id            NUMBER GENERATED ALWAYS AS IDENTITY,
    started_at        TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    finished_at       TIMESTAMP WITH TIME ZONE,
    status            VARCHAR2(20) DEFAULT 'RUNNING' NOT NULL,
    http_status       NUMBER(3),
    records_received  NUMBER DEFAULT 0 NOT NULL,
    records_inserted  NUMBER DEFAULT 0 NOT NULL,
    records_updated   NUMBER DEFAULT 0 NOT NULL,
    records_unchanged NUMBER DEFAULT 0 NOT NULL,
    error_message     VARCHAR2(4000),

    CONSTRAINT pk_fx_sync_log
        PRIMARY KEY (log_id),

    CONSTRAINT ck_fx_sync_log_status
        CHECK (status IN ('RUNNING', 'SUCCESS', 'ERROR'))
);