CREATE OR REPLACE PACKAGE pkg_fx_integration AS

    FUNCTION fetch_rates (
        p_limit IN PLS_INTEGER DEFAULT 5
    ) RETURN CLOB;

    PROCEDURE sync_rates (
        p_limit IN PLS_INTEGER DEFAULT 5
    );

END pkg_fx_integration;
/