INSERT INTO fx_currency_series (
    series_code,
    base_currency,
    quote_currency,
    rate_type,
    description
) VALUES (
    1,
    'USD',
    'BRL',
    'SELL',
    'US Dollar - Selling Rate'
);

INSERT INTO fx_currency_series (
    series_code,
    base_currency,
    quote_currency,
    rate_type,
    description
) VALUES (
    21619,
    'EUR',
    'BRL',
    'SELL',
    'Euro - Selling Rate'
);

COMMIT;