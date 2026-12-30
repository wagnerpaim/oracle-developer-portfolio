CREATE TABLE fx_currency_series (

    series_code       NUMBER(10) NOT NULL,
    base_currency     VARCHAR2(3 CHAR) NOT NULL,
    quote_currency    VARCHAR2(3 CHAR) NOT NULL,
    rate_type         VARCHAR2(4 CHAR) DEFAULT 'SELL' NOT NULL,
    description       VARCHAR2(200 CHAR) NOT NULL,
    is_active         CHAR(1) DEFAULT 'Y' NOT NULL,
    initial_load_days NUMBER(4) DEFAULT 90 NOT NULL,
    lookback_days     NUMBER(4) DEFAULT 7 NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE
                      DEFAULT SYSTIMESTAMP NOT NULL,

    CONSTRAINT pk_fx_currency_series
        PRIMARY KEY (series_code),

    CONSTRAINT uk_fx_currency_series_pair
        UNIQUE (
            base_currency,
            quote_currency,
            rate_type
        ),

    CONSTRAINT ck_fx_currency_series_code
        CHECK (series_code > 0),

    CONSTRAINT ck_fx_currency_series_pair
        CHECK (base_currency <> quote_currency),

    CONSTRAINT ck_fx_currency_series_type
        CHECK (rate_type IN ('BUY', 'SELL')),

    CONSTRAINT ck_fx_currency_series_active
        CHECK (is_active IN ('Y', 'N')),

    CONSTRAINT ck_fx_currency_series_initial
        CHECK (initial_load_days > 0),

    CONSTRAINT ck_fx_currency_series_lookback
        CHECK (lookback_days >= 0)

);