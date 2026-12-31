prompt --application/pages/page_00020
begin
--   Manifest
--     PAGE: 00020
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.2'
,p_default_workspace_id=>8563780235030412
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'WKSP_PORTFOLIO2027'
);
wwv_flow_imp_page.create_page(
 p_id=>20
,p_name=>'Synchronization Logs'
,p_alias=>'SYNCHRONIZATION-LOGS'
,p_step_title=>'Synchronization Logs'
,p_autocomplete_on_off=>'OFF'
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'.fx-log-status {',
'    display: inline-block;',
'    padding: 4px 10px;',
'    border-radius: 12px;',
'    font-size: 0.75rem;',
'    font-weight: 700;',
'    white-space: nowrap;',
'}',
'',
'.fx-log-status[data-status="SUCCESS"] {',
'    background-color: #dcfce7;',
'    color: #166534;',
'}',
'',
'.fx-log-status[data-status="ERROR"] {',
'    background-color: #fee2e2;',
'    color: #991b1b;',
'}',
'',
'.fx-log-status[data-status="RUNNING"] {',
'    background-color: #dbeafe;',
'    color: #1e40af;',
'}'))
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_page_component_map=>'18'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(19541960564955371)
,p_plug_name=>'Breadcrumb'
,p_static_id=>'breadcrumb'
,p_region_template_options=>'#DEFAULT#:t-BreadcrumbRegion--useBreadcrumbTitle'
,p_component_template_options=>'#DEFAULT#'
,p_plug_template=>2534890969069732905
,p_plug_display_sequence=>10
,p_plug_display_point=>'REGION_POSITION_01'
,p_plug_item_display_point=>'ABOVE'
,p_menu_id=>wwv_flow_imp.id(9169404765097841)
,p_plug_source_type=>'NATIVE_BREADCRUMB'
,p_menu_template_id=>4075790987805660140
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9187973693077421)
,p_plug_name=>'Filters'
,p_static_id=>'filters'
,p_region_template_options=>'#DEFAULT#:t-Region--scrollBody'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>5
,p_plug_item_display_point=>'ABOVE'
,p_location=>null
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(19542569231955130)
,p_plug_name=>'Synchronization Logs'
,p_static_id=>'synchronization-logs'
,p_region_template_options=>'#DEFAULT#:t-IRR-region--hideHeader js-addHiddenHeadingRoleDesc'
,p_plug_template=>2103954283454391425
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_query_type=>'SQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'WITH sync_runs AS (',
'    SELECT l.*,',
'           l.finished_at - l.started_at AS elapsed_time',
'      FROM fx_sync_log l',
')',
'SELECT l.log_id,',
'       l.series_code,',
'       CASE',
'           WHEN l.series_code IS NULL THEN',
'               ''Not specified''',
'           WHEN c.series_code IS NULL THEN',
'               ''Unregistered series''',
'           ELSE',
'               c.base_currency || '' / '' || c.quote_currency',
'       END AS currency_pair,',
'       l.sync_mode,',
'       l.execution_source,',
'       l.status,',
'       l.http_status,',
'       l.started_at AT TIME ZONE ''America/Sao_Paulo''',
'           AS started_at,',
'       ROUND(',
'           EXTRACT(DAY FROM l.elapsed_time) * 86400 +',
'           EXTRACT(HOUR FROM l.elapsed_time) * 3600 +',
'           EXTRACT(MINUTE FROM l.elapsed_time) * 60 +',
'           EXTRACT(SECOND FROM l.elapsed_time),',
'           3',
'       ) AS duration_seconds,',
'       l.records_received,',
'       l.records_inserted,',
'       l.records_updated,',
'       l.records_unchanged',
'  FROM sync_runs l',
'  LEFT JOIN fx_currency_series c',
'    ON c.series_code = l.series_code',
' WHERE (',
'           :P20_SERIES_CODE IS NULL',
'           OR l.series_code = TO_NUMBER(',
'               :P20_SERIES_CODE DEFAULT NULL ON CONVERSION ERROR',
'           )',
'       )',
'   AND (',
'           :P20_STATUS IS NULL',
'           OR l.status = :P20_STATUS',
'       )',
'   AND (',
'           :P20_EXECUTION_SOURCE IS NULL',
'           OR l.execution_source = :P20_EXECUTION_SOURCE',
'       )',
'   AND (',
'           :P20_FROM_DATE IS NULL',
'           OR l.started_at >= FROM_TZ(',
'               CAST(',
'                   TO_DATE(',
'                       :P20_FROM_DATE DEFAULT NULL ON CONVERSION ERROR,',
'                       ''FXYYYY-MM-DD''',
'                   ) AS TIMESTAMP',
'               ),',
'               ''America/Sao_Paulo''',
'           )',
'       )',
'   AND (',
'           :P20_TO_DATE IS NULL',
'           OR l.started_at < FROM_TZ(',
'               CAST(',
'                   TO_DATE(',
'                       :P20_TO_DATE DEFAULT NULL ON CONVERSION ERROR,',
'                       ''FXYYYY-MM-DD''',
'                   ) + 1 AS TIMESTAMP',
'               ),',
'               ''America/Sao_Paulo''',
'           )',
'       )'))
,p_plug_source_type=>'NATIVE_IR'
,p_ajax_items_to_submit=>'P20_SERIES_CODE,P20_STATUS,P20_EXECUTION_SOURCE,P20_FROM_DATE,P20_TO_DATE'
,p_prn_content_disposition=>'ATTACHMENT'
,p_prn_units=>'INCHES'
,p_prn_paper_size=>'LETTER'
,p_prn_width=>11
,p_prn_height=>8.5
,p_prn_orientation=>'HORIZONTAL'
,p_prn_page_header_font_color=>'#000000'
,p_prn_page_header_font_family=>'Helvetica'
,p_prn_page_header_font_weight=>'normal'
,p_prn_page_header_font_size=>'12'
,p_prn_page_footer_font_color=>'#000000'
,p_prn_page_footer_font_family=>'Helvetica'
,p_prn_page_footer_font_weight=>'normal'
,p_prn_page_footer_font_size=>'12'
,p_prn_header_bg_color=>'#EEEEEE'
,p_prn_header_font_color=>'#000000'
,p_prn_header_font_family=>'Helvetica'
,p_prn_header_font_weight=>'bold'
,p_prn_header_font_size=>'10'
,p_prn_body_bg_color=>'#FFFFFF'
,p_prn_body_font_color=>'#000000'
,p_prn_body_font_family=>'Helvetica'
,p_prn_body_font_weight=>'normal'
,p_prn_body_font_size=>'10'
,p_prn_border_width=>.5
,p_prn_page_header_alignment=>'CENTER'
,p_prn_page_footer_alignment=>'CENTER'
,p_prn_border_color=>'#666666'
,p_ai_enabled=>false
);
wwv_flow_imp_page.create_worksheet(
 p_id=>wwv_flow_imp.id(19542685060955130)
,p_max_row_count_message=>'The maximum row count for this report is #MAX_ROW_COUNT# rows.  Please apply a filter to reduce the number of records in your query.'
,p_no_data_found_message=>'No data found.'
,p_pagination_type=>'ROWS_X_TO_Y'
,p_pagination_display_pos=>'BOTTOM_RIGHT'
,p_report_list_mode=>'TABS'
,p_lazy_loading=>false
,p_show_detail_link=>'N'
,p_show_notify=>'Y'
,p_download_formats=>'CSV:HTML:XLSX:PDF'
,p_enable_mail_download=>'Y'
,p_internal_uid=>19542685060955130
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19544674755955106)
,p_db_column_name=>'CURRENCY_PAIR'
,p_display_order=>3
,p_column_identifier=>'C'
,p_column_label=>'Currency Pair'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19547142701955097)
,p_db_column_name=>'DURATION_SECONDS'
,p_display_order=>9
,p_column_identifier=>'I'
,p_column_label=>'Duration (s)'
,p_column_type=>'NUMBER'
,p_heading_alignment=>'RIGHT'
,p_column_alignment=>'RIGHT'
,p_format_mask=>'FM999999990D000'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19545493422955103)
,p_db_column_name=>'EXECUTION_SOURCE'
,p_display_order=>5
,p_column_identifier=>'E'
,p_column_label=>'Execution Source'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19546266358955100)
,p_db_column_name=>'HTTP_STATUS'
,p_display_order=>7
,p_column_identifier=>'G'
,p_column_label=>'HTTP Status'
,p_column_type=>'NUMBER'
,p_heading_alignment=>'RIGHT'
,p_column_alignment=>'RIGHT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19543912265955115)
,p_db_column_name=>'LOG_ID'
,p_display_order=>1
,p_column_identifier=>'A'
,p_column_label=>'Log ID'
,p_column_link=>'f?p=&APP_ID.:21:&SESSION.::&DEBUG.:21:P21_LOG_ID:#LOG_ID#'
,p_column_linktext=>'#LOG_ID#'
,p_column_type=>'NUMBER'
,p_heading_alignment=>'RIGHT'
,p_column_alignment=>'RIGHT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19547887854955094)
,p_db_column_name=>'RECORDS_INSERTED'
,p_display_order=>11
,p_column_identifier=>'K'
,p_column_label=>'Inserted'
,p_column_type=>'NUMBER'
,p_heading_alignment=>'RIGHT'
,p_column_alignment=>'RIGHT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19547532734955096)
,p_db_column_name=>'RECORDS_RECEIVED'
,p_display_order=>10
,p_column_identifier=>'J'
,p_column_label=>'Received'
,p_column_type=>'NUMBER'
,p_heading_alignment=>'RIGHT'
,p_column_alignment=>'RIGHT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19548689363955091)
,p_db_column_name=>'RECORDS_UNCHANGED'
,p_display_order=>13
,p_column_identifier=>'M'
,p_column_label=>'Unchanged'
,p_column_type=>'NUMBER'
,p_heading_alignment=>'RIGHT'
,p_column_alignment=>'RIGHT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19548344946955093)
,p_db_column_name=>'RECORDS_UPDATED'
,p_display_order=>12
,p_column_identifier=>'L'
,p_column_label=>'Updated'
,p_column_type=>'NUMBER'
,p_heading_alignment=>'RIGHT'
,p_column_alignment=>'RIGHT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19544355208955108)
,p_db_column_name=>'SERIES_CODE'
,p_display_order=>2
,p_column_identifier=>'B'
,p_column_label=>'BCB Series Code'
,p_column_type=>'NUMBER'
,p_heading_alignment=>'RIGHT'
,p_column_alignment=>'RIGHT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19546704171955099)
,p_db_column_name=>'STARTED_AT'
,p_display_order=>8
,p_column_identifier=>'H'
,p_column_label=>unistr('Started At (S\00E3o Paulo)')
,p_column_type=>'DATE'
,p_heading_alignment=>'LEFT'
,p_format_mask=>'YYYY-MM-DD HH24:MI:SS'
,p_tz_dependent=>'N'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19545895743955102)
,p_db_column_name=>'STATUS'
,p_display_order=>6
,p_column_identifier=>'F'
,p_column_label=>'Status'
,p_column_html_expression=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<span class="fx-log-status"',
'      data-status="#STATUS!ATTR#">',
'    #STATUS!HTML#',
'</span>'))
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(19545133454955105)
,p_db_column_name=>'SYNC_MODE'
,p_display_order=>4
,p_column_identifier=>'D'
,p_column_label=>'Sync Mode'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_rpt(
 p_id=>wwv_flow_imp.id(19549229422954553)
,p_application_user=>'APXWS_DEFAULT'
,p_report_seq=>10
,p_report_alias=>'primary'
,p_status=>'PUBLIC'
,p_is_default=>'Y'
,p_report_columns=>'LOG_ID:SERIES_CODE:CURRENCY_PAIR:SYNC_MODE:EXECUTION_SOURCE:STATUS:HTTP_STATUS:STARTED_AT:DURATION_SECONDS:RECORDS_RECEIVED:RECORDS_INSERTED:RECORDS_UPDATED:RECORDS_UNCHANGED'
,p_sort_column_1=>'LOG_ID'
,p_sort_direction_1=>'DESC'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(9188803659077430)
,p_button_sequence=>60
,p_button_plug_id=>wwv_flow_imp.id(9187973693077421)
,p_button_name=>'CLEAR_FILTERS'
,p_static_id=>'clear-filters'
,p_show_as_disabled=>false
,p_button_action=>'DEFINED_BY_DA'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>2086257187394300437
,p_button_image_alt=>'Clear Filters'
,p_button_position=>'EDIT'
,p_warn_on_unsaved_changes=>null
,p_icon_css_classes=>'fa-undo'
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9188226856077424)
,p_name=>'P20_EXECUTION_SOURCE'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(9187973693077421)
,p_prompt=>'Execution Source'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>'STATIC:Manual;MANUAL,Scheduled;SCHEDULED'
,p_lov_display_null=>'YES'
,p_lov_null_text=>'All sources'
,p_cHeight=>1
,p_begin_on_new_line=>'N'
,p_colspan=>4
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'YES'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9188333912077425)
,p_name=>'P20_FROM_DATE'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(9187973693077421)
,p_prompt=>'From Date'
,p_format_mask=>'YYYY-MM-DD'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_DATE_PICKER_APEX'
,p_cSize=>30
,p_colspan=>6
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'display_as', 'POPUP',
  'max_date', 'NONE',
  'min_date', 'NONE',
  'multiple_months', 'N',
  'show_time', 'N',
  'use_defaults', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9188071720077422)
,p_name=>'P20_SERIES_CODE'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(9187973693077421)
,p_prompt=>'Currency'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'SELECT base_currency || '' / '' ||',
'       quote_currency || '' ('' ||',
'       rate_type || '')'' AS display_value,',
'       series_code AS return_value',
'  FROM fx_currency_series',
' ORDER BY base_currency,',
'          quote_currency,',
'          rate_type'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'All currencies'
,p_cHeight=>1
,p_colspan=>4
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'YES'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9188171932077423)
,p_name=>'P20_STATUS'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(9187973693077421)
,p_prompt=>'Status'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>'STATIC:Success;SUCCESS,Error;ERROR,Running;RUNNING'
,p_lov_display_null=>'YES'
,p_lov_null_text=>'All statuses'
,p_cHeight=>1
,p_begin_on_new_line=>'N'
,p_colspan=>4
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'YES'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9188429208077426)
,p_name=>'P20_TO_DATE'
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(9187973693077421)
,p_prompt=>'To Date'
,p_format_mask=>'YYYY-MM-DD'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_DATE_PICKER_APEX'
,p_cSize=>30
,p_begin_on_new_line=>'N'
,p_colspan=>6
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'display_as', 'POPUP',
  'max_date', 'NONE',
  'min_date', 'NONE',
  'multiple_months', 'N',
  'show_time', 'N',
  'use_defaults', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(9188924156077431)
,p_name=>'Clear Synchronization Logs Filters'
,p_static_id=>'clear-synchronization-logs-filters'
,p_event_sequence=>20
,p_triggering_element_type=>'BUTTON'
,p_triggering_button_id=>wwv_flow_imp.id(9188803659077430)
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'click'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9189058455077432)
,p_event_id=>wwv_flow_imp.id(9188924156077431)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_name=>'Reset Synchronization Log Filters'
,p_static_id=>'native-javascript-code'
,p_action=>'NATIVE_JAVASCRIPT_CODE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'js_code', wwv_flow_string.join(wwv_flow_t_varchar2(
    'apex.item("P20_SERIES_CODE").setValue("", null, true);',
    'apex.item("P20_STATUS").setValue("", null, true);',
    'apex.item("P20_EXECUTION_SOURCE").setValue("", null, true);',
    'apex.item("P20_FROM_DATE").setValue("", null, true);',
    'apex.item("P20_TO_DATE").setValue("", null, true);',
    '',
    'apex.message.clearErrors();')))).to_clob
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9189132779077433)
,p_event_id=>wwv_flow_imp.id(9188924156077431)
,p_event_result=>'TRUE'
,p_action_sequence=>20
,p_execute_on_page_init=>'N'
,p_name=>'Refresh Synchronization Logs Report'
,p_static_id=>'native-refresh'
,p_action=>'NATIVE_REFRESH'
,p_affected_elements_type=>'REGION'
,p_affected_region_id=>wwv_flow_imp.id(19542569231955130)
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'maintain_pagination', 'N')).to_clob
);
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(9188514158077427)
,p_name=>'Refresh Synchronization Logs'
,p_static_id=>'refresh-synchronization-logs'
,p_event_sequence=>10
,p_triggering_element_type=>'ITEM'
,p_triggering_element=>'P20_SERIES_CODE,P20_STATUS,P20_EXECUTION_SOURCE,P20_FROM_DATE,P20_TO_DATE'
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'change'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9188698863077428)
,p_event_id=>wwv_flow_imp.id(9188514158077427)
,p_event_result=>'TRUE'
,p_action_sequence=>5
,p_execute_on_page_init=>'N'
,p_name=>'Validate Synchronization Log Date Range'
,p_static_id=>'native-javascript-code'
,p_action=>'NATIVE_JAVASCRIPT_CODE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'js_code', wwv_flow_string.join(wwv_flow_t_varchar2(
    'const fromDate = apex.item("P20_FROM_DATE").getValue();',
    'const toDate = apex.item("P20_TO_DATE").getValue();',
    '',
    'apex.message.clearErrors();',
    '',
    'if (fromDate && toDate && fromDate > toDate) {',
    '    apex.message.showErrors([',
    '        {',
    '            type: "error",',
    '            location: ["inline"],',
    '            pageItem: "P20_TO_DATE",',
    '            message: "End date must be greater than or equal to start date.",',
    '            unsafe: false',
    '        }',
    '    ]);',
    '}')))).to_clob
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9188726686077429)
,p_event_id=>wwv_flow_imp.id(9188514158077427)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_name=>'Refresh Synchronization Logs Report'
,p_static_id=>'native-refresh'
,p_action=>'NATIVE_REFRESH'
,p_affected_elements_type=>'REGION'
,p_affected_region_id=>wwv_flow_imp.id(19542569231955130)
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'maintain_pagination', 'N')).to_clob
);
wwv_flow_imp.component_end;
end;
/
