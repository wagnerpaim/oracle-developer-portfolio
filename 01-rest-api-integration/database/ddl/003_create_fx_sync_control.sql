CREATE TABLE fx_sync_control (
    control_id NUMBER(1) NOT NULL,

    CONSTRAINT pk_fx_sync_control
        PRIMARY KEY (control_id),

    CONSTRAINT ck_fx_sync_control
        CHECK (control_id = 1)
);

INSERT INTO fx_sync_control (
    control_id
) VALUES (
    1
);

COMMIT;