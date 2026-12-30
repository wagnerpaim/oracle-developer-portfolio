CREATE TABLE fx_exchange_rate (
    series_code NUMBER(10) NOT NULL,
    rate_date   DATE NOT NULL,
    rate_value  NUMBER(18,8) NOT NULL,
    created_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    updated_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,

    CONSTRAINT pk_fx_exchange_rate
        PRIMARY KEY (series_code, rate_date),

    CONSTRAINT ck_fx_rate_positive
        CHECK (rate_value > 0),

    CONSTRAINT ck_fx_rate_date
        CHECK (rate_date = TRUNC(rate_date))
);