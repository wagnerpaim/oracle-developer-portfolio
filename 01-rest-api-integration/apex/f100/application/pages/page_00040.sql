prompt --application/pages/page_00040
begin
--   Manifest
--     PAGE: 00040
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
 p_id=>40
,p_name=>'Manual Synchronization'
,p_alias=>'MANUAL-SYNCHRONIZATION'
,p_step_title=>'Manual Synchronization'
,p_autocomplete_on_off=>'OFF'
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'#fx-sync-parameters,',
'#fx-sync-actions {',
'    max-width: 960px;',
'    margin-inline: auto;',
'}',
'',
'#fx-sync-mode-help {',
'    display: block;',
'    margin-top: 8px;',
'    padding: 12px 16px;',
'    background-color: #f0f7f8;',
'    border-left: 3px solid #0f766e;',
'    border-radius: 4px;',
'    color: #475569;',
'    font-size: 13px;',
'    line-height: 1.5;',
'}'))
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_required_role=>wwv_flow_imp.id(9806212324540219)
,p_protection_level=>'C'
,p_page_component_map=>'16'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9970476399825818)
,p_plug_name=>'Breadcrumb'
,p_static_id=>'breadcrumb'
,p_region_template_options=>'#DEFAULT#:t-BreadcrumbRegion--useBreadcrumbTitle'
,p_component_template_options=>'#DEFAULT#'
,p_plug_template=>2534890969069732905
,p_plug_display_sequence=>10
,p_plug_display_point=>'REGION_POSITION_01'
,p_plug_item_display_point=>'ABOVE'
,p_location=>null
,p_menu_id=>wwv_flow_imp.id(9169404765097841)
,p_plug_source_type=>'NATIVE_BREADCRUMB'
,p_menu_template_id=>4075790987805660140
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9969420700825808)
,p_plug_name=>'Synchronization Actions'
,p_static_id=>'fx-sync-actions'
,p_region_name=>'fx-sync-actions'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>2129856781885180476
,p_plug_display_sequence=>20
,p_plug_item_display_point=>'ABOVE'
,p_location=>null
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9190433994077446)
,p_plug_name=>'Synchronization Parameters'
,p_static_id=>'fx-sync-parameters'
,p_region_name=>'fx-sync-parameters'
,p_region_template_options=>'#DEFAULT#:t-Region--scrollBody'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_location=>null
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(9969545513825809)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(9969420700825808)
,p_button_name=>'RUN_SYNC'
,p_static_id=>'run-sync'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>2086257187394300437
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Run Synchronization'
,p_button_position=>'NEXT'
,p_show_processing=>'Y'
,p_confirm_message=>'Are you sure you want to run the synchronization?'
,p_confirm_style=>'information'
,p_icon_css_classes=>'fa-refresh'
,p_security_scheme=>wwv_flow_imp.id(9806212324540219)
);
wwv_flow_imp_page.create_page_branch(
 p_id=>wwv_flow_imp.id(9970381288825817)
,p_branch_name=>'Return to Manual Synchronization'
,p_branch_action=>'f?p=&APP_ID.:40:&SESSION.::&DEBUG.:40::&success_msg=#SUCCESS_MSG#'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_when_button_id=>wwv_flow_imp.id(9969545513825809)
,p_branch_sequence=>10
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9190800947077450)
,p_name=>'P40_FROM_DATE'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(9190433994077446)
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
 p_id=>wwv_flow_imp.id(9190797362077449)
,p_name=>'P40_LIMIT'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(9190433994077446)
,p_item_default=>'5'
,p_prompt=>'Number of Records'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>30
,p_colspan=>6
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_help_text=>wwv_flow_string.join(wwv_flow_t_varchar2(
'Number of latest exchange rates to retrieve.',
'Enter a whole number between 1 and 1000.'))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'disabled', 'N',
  'submit_when_enter_pressed', 'N',
  'subtype', 'TEXT',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9190523381077447)
,p_name=>'P40_SERIES_CODE'
,p_is_required=>true
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(9190433994077446)
,p_prompt=>'Currency'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'SELECT base_currency',
'       || '' / ''',
'       || quote_currency',
'       || '' (''',
'       || rate_type',
'       || '')'' AS display_value,',
'       series_code AS return_value',
'  FROM fx_currency_series',
' WHERE is_active = ''Y''',
' ORDER BY base_currency,',
'          quote_currency,',
'          rate_type'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'Select a currency'
,p_cHeight=>1
,p_colspan=>12
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'YES'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9190661629077448)
,p_name=>'P40_SYNC_MODE'
,p_is_required=>true
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(9190433994077446)
,p_item_default=>'INCREMENTAL'
,p_prompt=>'Synchronization Mode'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_RADIOGROUP'
,p_lov=>'STATIC:Incremental;INCREMENTAL,Latest;LATEST,Period;PERIOD'
,p_colspan=>12
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_inline_help_text=>'<span id="fx-sync-mode-help" aria-live="polite">Retrieves missing and recent exchange rates based on the configured lookback period.</span>'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'number_of_columns', '3',
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9968795283825801)
,p_name=>'P40_TO_DATE'
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(9190433994077446)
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
wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(9969689212825810)
,p_validation_name=>'Validate Currency Series'
,p_static_id=>'validate-currency-series'
,p_validation_sequence=>10
,p_validation=>wwv_flow_string.join(wwv_flow_t_varchar2(
':P40_SERIES_CODE IS NOT NULL',
'AND REGEXP_LIKE(:P40_SERIES_CODE, ''^[1-9][0-9]{0,9}$'')'))
,p_validation2=>'PLSQL'
,p_validation_type=>'EXPRESSION'
,p_error_message=>'Select a valid currency series.'
,p_when_button_pressed=>wwv_flow_imp.id(9969545513825809)
,p_associated_item=>wwv_flow_imp.id(9190523381077447)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(9970107362825815)
,p_validation_name=>'Validate Date Range'
,p_static_id=>'validate-date-range'
,p_validation_sequence=>60
,p_validation=>wwv_flow_string.join(wwv_flow_t_varchar2(
'TO_DATE(',
'    :P40_FROM_DATE DEFAULT NULL ON CONVERSION ERROR,',
'    ''FXYYYY-MM-DD''',
') IS NULL',
'OR',
'TO_DATE(',
'    :P40_TO_DATE DEFAULT NULL ON CONVERSION ERROR,',
'    ''FXYYYY-MM-DD''',
') IS NULL',
'OR',
'TO_DATE(',
'    :P40_FROM_DATE DEFAULT NULL ON CONVERSION ERROR,',
'    ''FXYYYY-MM-DD''',
') <=',
'TO_DATE(',
'    :P40_TO_DATE DEFAULT NULL ON CONVERSION ERROR,',
'    ''FXYYYY-MM-DD''',
')'))
,p_validation2=>'PLSQL'
,p_validation_type=>'EXPRESSION'
,p_error_message=>'End date must be greater than or equal to start date.'
,p_validation_condition=>'P40_SYNC_MODE'
,p_validation_condition2=>'PERIOD'
,p_validation_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_when_button_pressed=>wwv_flow_imp.id(9969545513825809)
,p_associated_item=>wwv_flow_imp.id(9968795283825801)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(9969955045825813)
,p_validation_name=>'Validate From Date'
,p_static_id=>'validate-from-date'
,p_validation_sequence=>40
,p_validation=>wwv_flow_string.join(wwv_flow_t_varchar2(
'TO_DATE(',
'    :P40_FROM_DATE DEFAULT NULL ON CONVERSION ERROR,',
'    ''FXYYYY-MM-DD''',
') IS NOT NULL'))
,p_validation2=>'PLSQL'
,p_validation_type=>'EXPRESSION'
,p_error_message=>'Enter a valid start date in YYYY-MM-DD format.'
,p_validation_condition=>'P40_SYNC_MODE'
,p_validation_condition2=>'PERIOD'
,p_validation_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_when_button_pressed=>wwv_flow_imp.id(9969545513825809)
,p_associated_item=>wwv_flow_imp.id(9190800947077450)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(9969842837825812)
,p_validation_name=>'Validate Record Limit'
,p_static_id=>'validate-record-limit'
,p_validation_sequence=>30
,p_validation=>wwv_flow_string.join(wwv_flow_t_varchar2(
':P40_LIMIT IS NOT NULL',
'AND REGEXP_LIKE(:P40_LIMIT, ''^([1-9][0-9]{0,2}|1000)$'')'))
,p_validation2=>'PLSQL'
,p_validation_type=>'EXPRESSION'
,p_error_message=>'Enter a whole number between 1 and 1000.'
,p_validation_condition=>'P40_SYNC_MODE'
,p_validation_condition2=>'LATEST'
,p_validation_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_when_button_pressed=>wwv_flow_imp.id(9969545513825809)
,p_associated_item=>wwv_flow_imp.id(9190797362077449)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(9969722640825811)
,p_validation_name=>'Validate Synchronization Mode'
,p_static_id=>'validate-synchronization-mode'
,p_validation_sequence=>20
,p_validation=>wwv_flow_string.join(wwv_flow_t_varchar2(
':P40_SYNC_MODE IS NOT NULL',
'AND :P40_SYNC_MODE IN (''INCREMENTAL'', ''LATEST'', ''PERIOD'')'))
,p_validation2=>'PLSQL'
,p_validation_type=>'EXPRESSION'
,p_error_message=>'Select a valid synchronization mode.'
,p_when_button_pressed=>wwv_flow_imp.id(9969545513825809)
,p_associated_item=>wwv_flow_imp.id(9190661629077448)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(9970069126825814)
,p_validation_name=>'Validate To Date'
,p_static_id=>'validate-to-date'
,p_validation_sequence=>50
,p_validation=>wwv_flow_string.join(wwv_flow_t_varchar2(
'TO_DATE(',
'    :P40_TO_DATE DEFAULT NULL ON CONVERSION ERROR,',
'    ''FXYYYY-MM-DD''',
') IS NOT NULL'))
,p_validation2=>'PLSQL'
,p_validation_type=>'EXPRESSION'
,p_error_message=>'Enter a valid end date in YYYY-MM-DD format.'
,p_validation_condition=>'P40_SYNC_MODE'
,p_validation_condition2=>'PERIOD'
,p_validation_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_when_button_pressed=>wwv_flow_imp.id(9969545513825809)
,p_associated_item=>wwv_flow_imp.id(9968795283825801)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(9968899667825802)
,p_name=>'Control Latest Mode Fields'
,p_static_id=>'control-latest-mode-fields'
,p_event_sequence=>10
,p_triggering_element_type=>'ITEM'
,p_triggering_element=>'P40_SYNC_MODE'
,p_condition_element=>'P40_SYNC_MODE'
,p_triggering_condition_type=>'EQUALS'
,p_triggering_expression=>'LATEST'
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'change'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9969012235825804)
,p_event_id=>wwv_flow_imp.id(9968899667825802)
,p_event_result=>'FALSE'
,p_action_sequence=>10
,p_execute_on_page_init=>'Y'
,p_name=>'Hide Record Limit'
,p_static_id=>'hide-record-limit'
,p_action=>'NATIVE_HIDE'
,p_affected_elements_type=>'ITEM'
,p_affected_elements=>'P40_LIMIT'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9968953091825803)
,p_event_id=>wwv_flow_imp.id(9968899667825802)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'Y'
,p_name=>'Show Record Limit'
,p_static_id=>'show-record-limit'
,p_action=>'NATIVE_SHOW'
,p_affected_elements_type=>'ITEM'
,p_affected_elements=>'P40_LIMIT'
);
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(9969129534825805)
,p_name=>'Control Period Mode Fields'
,p_static_id=>'control-period-mode-fields'
,p_event_sequence=>20
,p_triggering_element_type=>'ITEM'
,p_triggering_element=>'P40_SYNC_MODE'
,p_condition_element=>'P40_SYNC_MODE'
,p_triggering_condition_type=>'EQUALS'
,p_triggering_expression=>'PERIOD'
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'change'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9969313853825807)
,p_event_id=>wwv_flow_imp.id(9969129534825805)
,p_event_result=>'FALSE'
,p_action_sequence=>10
,p_execute_on_page_init=>'Y'
,p_name=>'Hide Period Dates'
,p_static_id=>'hide-period-dates'
,p_action=>'NATIVE_HIDE'
,p_affected_elements_type=>'ITEM'
,p_affected_elements=>'P40_FROM_DATE,P40_TO_DATE'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9969288122825806)
,p_event_id=>wwv_flow_imp.id(9969129534825805)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'Y'
,p_name=>'Show Period Dates'
,p_static_id=>'show-period-dates'
,p_action=>'NATIVE_SHOW'
,p_affected_elements_type=>'ITEM'
,p_affected_elements=>'P40_FROM_DATE,P40_TO_DATE'
);
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(9970525516825819)
,p_name=>'Update Synchronization Mode Help'
,p_static_id=>'update-synchronization-mode-help'
,p_event_sequence=>30
,p_triggering_element_type=>'ITEM'
,p_triggering_element=>'P40_SYNC_MODE'
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'change'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9970601401825820)
,p_event_id=>wwv_flow_imp.id(9970525516825819)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'Y'
,p_name=>'Display Mode Description'
,p_static_id=>'display-mode-description'
,p_action=>'NATIVE_JAVASCRIPT_CODE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'js_code', wwv_flow_string.join(wwv_flow_t_varchar2(
    'const descriptions = {',
    '    INCREMENTAL:',
    '        "Retrieves missing and recent exchange rates based on the configured lookback period. Recommended for routine synchronization.",',
    '',
    '    LATEST:',
    '        "Retrieves the most recent exchange rate records, up to the specified record limit.",',
    '',
    '    PERIOD:',
    '        "Retrieves exchange rates within a specific date range. Useful for historical data recovery."',
    '};',
    '',
    'const mode = apex.item("P40_SYNC_MODE").getValue();',
    '',
    'const helpElement = document.getElementById(',
    '    "fx-sync-mode-help"',
    ');',
    '',
    'if (helpElement) {',
    '    helpElement.textContent = descriptions[mode] || "";',
    '}')))).to_clob
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(9970214959825816)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Execute Manual Synchronization'
,p_static_id=>'execute-manual-synchronization'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'DECLARE',
'    l_series_code NUMBER;',
'BEGIN',
'    l_series_code := TO_NUMBER(:P40_SERIES_CODE);',
'',
'    CASE :P40_SYNC_MODE',
'',
'        WHEN ''INCREMENTAL'' THEN',
'',
'            pkg_fx_integration.sync_incremental(',
'                p_series_code      => l_series_code,',
'                p_page_size        => 100,',
'                p_execution_source => ''MANUAL''',
'            );',
'',
'        WHEN ''LATEST'' THEN',
'',
'            pkg_fx_integration.sync_rates(',
'                p_series_code      => l_series_code,',
'                p_limit            => TO_NUMBER(:P40_LIMIT),',
'                p_execution_source => ''MANUAL''',
'            );',
'',
'        WHEN ''PERIOD'' THEN',
'',
'            pkg_fx_integration.sync_period(',
'                p_series_code      => l_series_code,',
'                p_from_date        => TO_DATE(',
'                    :P40_FROM_DATE,',
'                    ''FXYYYY-MM-DD''',
'                ),',
'                p_to_date          => TO_DATE(',
'                    :P40_TO_DATE,',
'                    ''FXYYYY-MM-DD''',
'                ),',
'                p_page_size        => 100,',
'                p_execution_source => ''MANUAL''',
'            );',
'',
'        ELSE',
'',
'            RAISE_APPLICATION_ERROR(',
'                -20050,',
'                ''Invalid synchronization mode.''',
'            );',
'',
'    END CASE;',
'END;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'Synchronization failed. Review Synchronization Logs for error details.'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when_button_id=>wwv_flow_imp.id(9969545513825809)
,p_process_success_message=>'Synchronization completed successfully. Review Synchronization Logs for execution details.'
,p_security_scheme=>wwv_flow_imp.id(9806212324540219)
,p_internal_uid=>9970214959825816
);
wwv_flow_imp.component_end;
end;
/
