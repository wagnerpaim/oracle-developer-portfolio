CREATE OR REPLACE PACKAGE pkg_fx_integration AS

    FUNCTION fetch_rates (
        p_limit IN PLS_INTEGER DEFAULT 5
    ) RETURN CLOB;

    PROCEDURE sync_rates (
        p_limit IN PLS_INTEGER DEFAULT 5
    );

    -- Synchronize an inclusive date range using offset pagination.
    PROCEDURE sync_period (
        p_from_date IN DATE,
        p_to_date   IN DATE,
        p_page_size IN PLS_INTEGER DEFAULT 100
    );

    -- Load missing dates and recheck a recent overlap.
    PROCEDURE sync_incremental (
        p_page_size IN PLS_INTEGER DEFAULT 100
    );

END pkg_fx_integration;
/
