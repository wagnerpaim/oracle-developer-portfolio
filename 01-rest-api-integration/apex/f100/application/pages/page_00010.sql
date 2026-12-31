prompt --application/pages/page_00010
begin
--   Manifest
--     PAGE: 00010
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
 p_id=>10
,p_name=>'Exchange Rates'
,p_alias=>'EXCHANGE-RATES'
,p_step_title=>'Exchange Rates'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_page_component_map=>'18'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9205691407857074)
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
 p_id=>wwv_flow_imp.id(9206474273856916)
,p_plug_name=>'Exchange Rates'
,p_static_id=>'exchange-rates'
,p_region_template_options=>'#DEFAULT#:t-IRR-region--hideHeader js-addHiddenHeadingRoleDesc'
,p_plug_template=>2103954283454391425
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_query_type=>'SQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'SELECT r.series_code,',
'',
'       c.base_currency || '' / '' ||',
'       c.quote_currency AS currency_pair,',
'',
'       c.rate_type,',
'       r.rate_date,',
'       r.rate_value,',
'',
'       r.created_at AT TIME ZONE',
'           ''America/Sao_Paulo'' AS created_at,',
'',
'       r.updated_at AT TIME ZONE',
'           ''America/Sao_Paulo'' AS updated_at',
'',
'  FROM fx_exchange_rate r',
'',
'  JOIN fx_currency_series c',
'    ON c.series_code = r.series_code',
'',
' WHERE (',
'           :P10_SERIES_CODE IS NULL',
'           OR r.series_code = TO_NUMBER(',
'               :P10_SERIES_CODE',
'               DEFAULT NULL ON CONVERSION ERROR',
'           )',
'       )',
'',
'   AND (',
'           :P10_FROM_DATE IS NULL',
'           OR r.rate_date >= TO_DATE(',
'               :P10_FROM_DATE',
'               DEFAULT NULL ON CONVERSION ERROR,',
'               ''FXYYYY-MM-DD''',
'           )',
'       )',
'',
'   AND (',
'           :P10_TO_DATE IS NULL',
'           OR r.rate_date <= TO_DATE(',
'               :P10_TO_DATE',
'               DEFAULT NULL ON CONVERSION ERROR,',
'               ''FXYYYY-MM-DD''',
'           )',
'       )'))
,p_plug_source_type=>'NATIVE_IR'
,p_ajax_items_to_submit=>'P10_SERIES_CODE,P10_FROM_DATE,P10_TO_DATE'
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
 p_id=>wwv_flow_imp.id(9206578994856916)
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
,p_internal_uid=>9206578994856916
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(9209664113856885)
,p_db_column_name=>'CREATED_AT'
,p_display_order=>6
,p_column_identifier=>'F'
,p_column_label=>unistr('Created At (S\00E3o Paulo)')
,p_column_type=>'DATE'
,p_heading_alignment=>'LEFT'
,p_format_mask=>'YYYY-MM-DD HH24:MI:SS'
,p_tz_dependent=>'N'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(9208104906856892)
,p_db_column_name=>'CURRENCY_PAIR'
,p_display_order=>2
,p_column_identifier=>'B'
,p_column_label=>'Currency Pair'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(9208928268856888)
,p_db_column_name=>'RATE_DATE'
,p_display_order=>4
,p_column_identifier=>'D'
,p_column_label=>'Rate Date'
,p_column_type=>'DATE'
,p_heading_alignment=>'LEFT'
,p_format_mask=>'YYYY-MM-DD'
,p_tz_dependent=>'N'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(9208542907856890)
,p_db_column_name=>'RATE_TYPE'
,p_display_order=>3
,p_column_identifier=>'C'
,p_column_label=>'Rate Type'
,p_column_type=>'STRING'
,p_heading_alignment=>'LEFT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(9209343189856887)
,p_db_column_name=>'RATE_VALUE'
,p_display_order=>5
,p_column_identifier=>'E'
,p_column_label=>'Exchange Rate'
,p_column_type=>'NUMBER'
,p_heading_alignment=>'RIGHT'
,p_column_alignment=>'RIGHT'
,p_format_mask=>'FM9999999990D00000000'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(9207721195856900)
,p_db_column_name=>'SERIES_CODE'
,p_display_order=>1
,p_column_identifier=>'A'
,p_column_label=>'BCB Series Code'
,p_column_type=>'NUMBER'
,p_heading_alignment=>'RIGHT'
,p_column_alignment=>'RIGHT'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(9210056970856884)
,p_db_column_name=>'UPDATED_AT'
,p_display_order=>7
,p_column_identifier=>'G'
,p_column_label=>unistr('Updated At (S\00E3o Paulo)')
,p_column_type=>'DATE'
,p_heading_alignment=>'LEFT'
,p_format_mask=>'YYYY-MM-DD HH24:MI:SS'
,p_tz_dependent=>'N'
,p_use_as_row_header=>'N'
,p_available_clientside=>'N'
);
wwv_flow_imp_page.create_worksheet_rpt(
 p_id=>wwv_flow_imp.id(9210482263856007)
,p_application_user=>'APXWS_DEFAULT'
,p_report_seq=>10
,p_report_alias=>'primary'
,p_status=>'PUBLIC'
,p_is_default=>'Y'
,p_report_columns=>'SERIES_CODE:CURRENCY_PAIR:RATE_TYPE:RATE_DATE:RATE_VALUE:CREATED_AT:UPDATED_AT'
,p_sort_column_1=>'RATE_DATE'
,p_sort_direction_1=>'DESC'
,p_sort_column_2=>'CURRENCY_PAIR'
,p_sort_direction_2=>'ASC'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9186873726077410)
,p_plug_name=>'Filters'
,p_static_id=>'filters'
,p_title=>'Filters'
,p_region_template_options=>'#DEFAULT#:t-Region--scrollBody'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>5
,p_plug_item_display_point=>'ABOVE'
,p_location=>null
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(9187587206077417)
,p_button_sequence=>40
,p_button_plug_id=>wwv_flow_imp.id(9186873726077410)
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
 p_id=>wwv_flow_imp.id(9187053333077412)
,p_name=>'P10_FROM_DATE'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(9186873726077410)
,p_prompt=>'From Date'
,p_format_mask=>'YYYY-MM-DD'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_DATE_PICKER_APEX'
,p_cSize=>30
,p_begin_on_new_line=>'N'
,p_colspan=>4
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
 p_id=>wwv_flow_imp.id(9186976981077411)
,p_name=>'P10_SERIES_CODE'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(9186873726077410)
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
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9187186174077413)
,p_name=>'P10_TO_DATE'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(9186873726077410)
,p_prompt=>'To Date'
,p_format_mask=>'YYYY-MM-DD'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_DATE_PICKER_APEX'
,p_cSize=>30
,p_begin_on_new_line=>'N'
,p_colspan=>4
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
 p_id=>wwv_flow_imp.id(9187624285077418)
,p_name=>'Clear Exchange Rate Filters'
,p_static_id=>'clear-exchange-rate-filters'
,p_event_sequence=>20
,p_triggering_element_type=>'BUTTON'
,p_triggering_button_id=>wwv_flow_imp.id(9187587206077417)
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'click'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9187770008077419)
,p_event_id=>wwv_flow_imp.id(9187624285077418)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_name=>'Reset Exchange Rate Filters'
,p_static_id=>'native-javascript-code'
,p_action=>'NATIVE_JAVASCRIPT_CODE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'js_code', wwv_flow_string.join(wwv_flow_t_varchar2(
    'apex.item("P10_SERIES_CODE").setValue("", null, true);',
    'apex.item("P10_FROM_DATE").setValue("", null, true);',
    'apex.item("P10_TO_DATE").setValue("", null, true);',
    '',
    'apex.message.clearErrors();')))).to_clob
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9187872600077420)
,p_event_id=>wwv_flow_imp.id(9187624285077418)
,p_event_result=>'TRUE'
,p_action_sequence=>20
,p_execute_on_page_init=>'N'
,p_name=>'Refresh Exchange Rates Report'
,p_static_id=>'native-refresh'
,p_action=>'NATIVE_REFRESH'
,p_affected_elements_type=>'REGION'
,p_affected_region_id=>wwv_flow_imp.id(9206474273856916)
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'maintain_pagination', 'N')).to_clob
);
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(9187278165077414)
,p_name=>'Refresh Exchange Rates'
,p_static_id=>'refresh-exchange-rates'
,p_event_sequence=>10
,p_triggering_element_type=>'ITEM'
,p_triggering_element=>'P10_SERIES_CODE, P10_FROM_DATE, P10_TO_DATE'
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'change'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9187395566077415)
,p_event_id=>wwv_flow_imp.id(9187278165077414)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_name=>'Refresh Exchange Rates Report'
,p_static_id=>'native-refresh'
,p_action=>'NATIVE_REFRESH'
,p_affected_elements_type=>'REGION'
,p_affected_region_id=>wwv_flow_imp.id(9206474273856916)
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'maintain_pagination', 'N')).to_clob
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9187470594077416)
,p_event_id=>wwv_flow_imp.id(9187278165077414)
,p_event_result=>'TRUE'
,p_action_sequence=>5
,p_execute_on_page_init=>'N'
,p_name=>'Validate Exchange Rate Date Range'
,p_static_id=>'validate-date-range'
,p_action=>'NATIVE_JAVASCRIPT_CODE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'js_code', wwv_flow_string.join(wwv_flow_t_varchar2(
    'const fromDate = apex.item("P10_FROM_DATE").getValue();',
    'const toDate = apex.item("P10_TO_DATE").getValue();',
    '',
    'apex.message.clearErrors();',
    '',
    'if (fromDate && toDate && fromDate > toDate) {',
    '',
    '    apex.message.showErrors([',
    '        {',
    '            type: "error",',
    '            location: ["inline"],',
    '            pageItem: "P10_TO_DATE",',
    '            message: "End date must be greater than or equal to start date.",',
    '            unsafe: false',
    '        }',
    '    ]);',
    '',
    '}')))).to_clob
);
wwv_flow_imp.component_end;
end;
/
