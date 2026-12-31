prompt --application/shared_components/security/authorizations/fx_administration_rights
begin
--   Manifest
--     SECURITY SCHEME: FX Administration Rights
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.2'
,p_default_workspace_id=>8563780235030412
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'WKSP_PORTFOLIO2027'
);
wwv_flow_imp_shared.create_security_scheme(
 p_id=>wwv_flow_imp.id(9806212324540219)
,p_name=>'FX Administration Rights'
,p_static_id=>'fx-administration-rights'
,p_scheme_type=>'NATIVE_FUNCTION_BODY'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'plsql_function_body', wwv_flow_string.join(wwv_flow_t_varchar2(
    'RETURN apex_acl.has_user_role(',
    '    p_application_id => :APP_ID,',
    '    p_user_name      => :APP_USER,',
    '    p_role_static_id => ''FX_ADMIN''',
    ');')))).to_clob
,p_error_message=>'You are not authorized to perform this operation.'
,p_version_scn=>'SH256:n-qebRFFGQKlGUhCzSWfQAVcF6e5vUz9FEQO5rcCIk8'
,p_caching=>'NOCACHE'
);
wwv_flow_imp.component_end;
end;
/
