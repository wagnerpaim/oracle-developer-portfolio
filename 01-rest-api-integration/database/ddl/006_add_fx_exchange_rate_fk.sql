ALTER TABLE fx_exchange_rate
    ADD CONSTRAINT fk_fx_exchange_rate_series
        FOREIGN KEY (series_code)
        REFERENCES fx_currency_series (series_code);