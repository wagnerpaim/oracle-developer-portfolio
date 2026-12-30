SET SERVEROUTPUT ON

DECLARE
    v_response CLOB;
BEGIN

    APEX_UTIL.SET_WORKSPACE(
        p_workspace => 'PORTFOLIO2027'
    );

    v_response := pkg_fx_integration.fetch_rates(
        p_limit => 5
    );

    DBMS_OUTPUT.PUT_LINE('HTTP STATUS: '
        || APEX_WEB_SERVICE.G_STATUS_CODE);

    DBMS_OUTPUT.PUT_LINE('RESPONSE:');

    DBMS_OUTPUT.PUT_LINE(
        DBMS_LOB.SUBSTR(v_response, 4000, 1)
    );

END;
/