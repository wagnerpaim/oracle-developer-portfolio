prompt --application/shared_components/navigation/lists/navigation_menu
begin
--   Manifest
--     LIST: Navigation Menu
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.2'
,p_default_workspace_id=>8563780235030412
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'WKSP_PORTFOLIO2027'
);
wwv_flow_imp_shared.create_list(
 p_id=>wwv_flow_imp.id(9169920260097834)
,p_name=>'Navigation Menu'
,p_static_id=>'navigation-menu'
,p_version_scn=>'SH256:649bIRIVrqHH1-6XtYaXjeDhWTf1SqtH5LX7AgcpJlI'
);
wwv_flow_imp_shared.create_list_item(
 p_id=>wwv_flow_imp.id(9797457768594650)
,p_list_item_display_sequence=>40
,p_list_item_link_text=>'Currency Settings'
,p_static_id=>'currency-settings'
,p_list_item_link_target=>'f?p=&APP_ID.:30:&SESSION.::&DEBUG.::::'
,p_list_item_icon=>'fa-cog'
,p_security_scheme=>wwv_flow_imp.id(9806212324540219)
,p_list_item_current_type=>'COLON_DELIMITED_PAGE_LIST'
,p_list_item_current_for_pages=>'30'
);
wwv_flow_imp_shared.create_list_item(
 p_id=>wwv_flow_imp.id(9205281233857083)
,p_list_item_display_sequence=>20
,p_list_item_link_text=>'Exchange Rates'
,p_static_id=>'exchange-rates'
,p_list_item_link_target=>'f?p=&APP_ID.:10:&SESSION.::&DEBUG.::::'
,p_list_item_icon=>'fa-table'
,p_list_item_current_type=>'COLON_DELIMITED_PAGE_LIST'
,p_list_item_current_for_pages=>'10'
);
wwv_flow_imp_shared.create_list_item(
 p_id=>wwv_flow_imp.id(9181196667097434)
,p_list_item_display_sequence=>10
,p_list_item_link_text=>'Dashboard'
,p_static_id=>'home'
,p_list_item_link_target=>'f?p=&APP_ID.:1:&SESSION.::&DEBUG.::::'
,p_list_item_icon=>'fa-home'
,p_list_item_current_type=>'TARGET_PAGE'
);
wwv_flow_imp_shared.create_list_item(
 p_id=>wwv_flow_imp.id(9966276177881983)
,p_list_item_display_sequence=>50
,p_list_item_link_text=>'Manual Synchronization'
,p_static_id=>'manual-synchronization'
,p_list_item_link_target=>'f?p=&APP_ID.:40:&SESSION.::&DEBUG.::::'
,p_list_item_icon=>'fa-refresh'
,p_security_scheme=>wwv_flow_imp.id(9806212324540219)
,p_list_item_current_type=>'TARGET_PAGE'
);
wwv_flow_imp_shared.create_list_item(
 p_id=>wwv_flow_imp.id(9786760587881788)
,p_list_item_display_sequence=>30
,p_list_item_link_text=>'Synchronization Logs'
,p_static_id=>'synchronization-logs'
,p_list_item_link_target=>'f?p=&APP_ID.:20:&SESSION.::&DEBUG.::::'
,p_list_item_icon=>'fa-history'
,p_list_item_current_type=>'TARGET_PAGE'
);
wwv_flow_imp.component_end;
end;
/
