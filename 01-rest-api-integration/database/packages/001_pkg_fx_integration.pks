CREATE OR REPLACE PACKAGE pkg_fx_integration AS

    -- The default series preserves the original USD interface.
    FUNCTION fetch_rates (
        p_limit       IN PLS_INTEGER DEFAULT 5,
        p_series_code IN NUMBER DEFAULT 1
    ) RETURN CLOB;

    PROCEDURE sync_rates (
        p_limit            IN PLS_INTEGER DEFAULT 5,
        p_series_code      IN NUMBER DEFAULT 1,
        p_execution_source IN VARCHAR2 DEFAULT 'MANUAL'
    );

    -- Synchronize an inclusive date range for one configured series.
    PROCEDURE sync_period (
        p_from_date        IN DATE,
        p_to_date          IN DATE,
        p_page_size        IN PLS_INTEGER DEFAULT 100,
        p_series_code      IN NUMBER DEFAULT 1,
        p_execution_source IN VARCHAR2 DEFAULT 'MANUAL'
    );

    -- Resolve the date range using the selected series configuration.
    PROCEDURE sync_incremental (
        p_page_size        IN PLS_INTEGER DEFAULT 100,
        p_series_code      IN NUMBER DEFAULT 1,
        p_execution_source IN VARCHAR2 DEFAULT 'MANUAL'
    );

END pkg_fx_integration;
/
