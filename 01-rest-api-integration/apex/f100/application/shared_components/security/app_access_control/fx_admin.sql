prompt --application/shared_components/security/app_access_control/fx_admin
begin
--   Manifest
--     ACL ROLE: FX_ADMIN
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.2'
,p_default_workspace_id=>8563780235030412
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'WKSP_PORTFOLIO2027'
);
wwv_flow_imp_shared.create_acl_role(
 p_id=>wwv_flow_imp.id(9805721478558143)
,p_static_id=>'FX_ADMIN'
,p_name=>'FX_ADMIN'
,p_description=>'Administrator of exchange rate integration'
,p_version_scn=>'SH256:QtywjjX4a8oxSsl1wg0bih_JxRnnMoKOLU7BH06BWYc'
);
wwv_flow_imp.component_end;
end;
/
