prompt --application/pages/page_00031
begin
--   Manifest
--     PAGE: 00031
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
 p_id=>31
,p_name=>'Edit Currency Settings'
,p_alias=>'EDIT-CURRENCY-SETTINGS'
,p_page_mode=>'MODAL'
,p_step_title=>'Edit Currency Settings'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>2103835248774687739
,p_page_template_options=>'#DEFAULT#'
,p_required_role=>wwv_flow_imp.id(9806212324540219)
,p_dialog_width=>'700'
,p_dialog_max_width=>'900'
,p_dialog_resizable=>'Y'
,p_protection_level=>'C'
,p_page_component_map=>'02'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9815736109438104)
,p_plug_name=>'Buttons'
,p_static_id=>'buttons'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>2129856781885180476
,p_plug_display_sequence=>20
,p_plug_display_point=>'REGION_POSITION_03'
,p_plug_item_display_point=>'ABOVE'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9808613111438133)
,p_plug_name=>'Edit Currency Settings'
,p_static_id=>'edit-currency-settings'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>4504868307683981366
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_query_type=>'TABLE'
,p_query_table=>'FX_CURRENCY_SERIES'
,p_include_rowid_column=>false
,p_is_editable=>true
,p_edit_operations=>'u'
,p_lost_update_check_type=>'VALUES'
,p_plug_source_type=>'NATIVE_FORM'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(9816173927438089)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(9815736109438104)
,p_button_name=>'CANCEL'
,p_static_id=>'cancel'
,p_show_as_disabled=>false
,p_button_action=>'DEFINED_BY_DA_ACTION'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Cancel'
,p_button_position=>'CLOSE'
,p_warn_on_unsaved_changes=>null
);
wwv_flow_imp_page.create_component_da_action(
 p_id=>wwv_flow_imp.id(9816624615438084)
,p_button_id=>wwv_flow_imp.id(9816173927438089)
,p_action_sequence=>10
,p_action=>'NATIVE_DIALOG_CANCEL'
,p_static_id=>'native-dialog-cancel'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(9817463451438080)
,p_button_sequence=>30
,p_button_plug_id=>wwv_flow_imp.id(9815736109438104)
,p_button_name=>'SAVE'
,p_static_id=>'save'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Save Changes'
,p_button_position=>'NEXT'
,p_button_condition=>'P31_SERIES_CODE'
,p_button_condition_type=>'ITEM_IS_NOT_NULL'
,p_database_action=>'UPDATE'
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9809400249438124)
,p_name=>'P31_BASE_CURRENCY'
,p_source_data_type=>'VARCHAR2'
,p_is_query_only=>true
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_item_source_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_prompt=>'Base Currency'
,p_source=>'BASE_CURRENCY'
,p_display_as=>'NATIVE_DISPLAY_ONLY'
,p_colspan=>6
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'based_on', 'VALUE',
  'format', 'PLAIN',
  'send_on_page_submit', 'Y',
  'show_line_breaks', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9812254920438114)
,p_name=>'P31_CREATED_AT'
,p_source_data_type=>'TIMESTAMP_TZ'
,p_is_query_only=>true
,p_item_sequence=>90
,p_item_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_item_source_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_source=>'CREATED_AT'
,p_display_as=>'NATIVE_HIDDEN'
,p_is_persistent=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9810608947438121)
,p_name=>'P31_DESCRIPTION'
,p_source_data_type=>'VARCHAR2'
,p_is_query_only=>true
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_item_source_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_prompt=>'Description'
,p_source=>'DESCRIPTION'
,p_display_as=>'NATIVE_DISPLAY_ONLY'
,p_begin_on_new_line=>'N'
,p_colspan=>6
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'based_on', 'VALUE',
  'format', 'PLAIN',
  'send_on_page_submit', 'Y',
  'show_line_breaks', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9811452963438119)
,p_name=>'P31_INITIAL_LOAD_DAYS'
,p_source_data_type=>'NUMBER'
,p_is_required=>true
,p_item_sequence=>70
,p_item_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_item_source_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_prompt=>'Initial Load Days'
,p_source=>'INITIAL_LOAD_DAYS'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>32
,p_cMaxlength=>255
,p_colspan=>6
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_help_text=>wwv_flow_string.join(wwv_flow_t_varchar2(
'Number of calendar days retrieved during the initial',
'synchronization when no historical rates exist for',
'this currency series.'))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'disabled', 'N',
  'submit_when_enter_pressed', 'N',
  'subtype', 'TEXT',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9811071682438120)
,p_name=>'P31_IS_ACTIVE'
,p_source_data_type=>'VARCHAR2'
,p_item_sequence=>60
,p_item_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_item_source_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_prompt=>'Active'
,p_source=>'IS_ACTIVE'
,p_display_as=>'NATIVE_YES_NO'
,p_colspan=>12
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'off_value', 'N',
  'on_value', 'Y',
  'use_defaults', 'N')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9811850601438115)
,p_name=>'P31_LOOKBACK_DAYS'
,p_source_data_type=>'NUMBER'
,p_is_required=>true
,p_item_sequence=>80
,p_item_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_item_source_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_prompt=>'Lookback Days'
,p_source=>'LOOKBACK_DAYS'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>32
,p_cMaxlength=>255
,p_begin_on_new_line=>'N'
,p_colspan=>6
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_help_text=>wwv_flow_string.join(wwv_flow_t_varchar2(
'Number of days before the latest stored rate date',
'that are reprocessed during incremental synchronization',
'to capture possible corrections.'))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'disabled', 'N',
  'submit_when_enter_pressed', 'N',
  'subtype', 'TEXT',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9809843340438122)
,p_name=>'P31_QUOTE_CURRENCY'
,p_source_data_type=>'VARCHAR2'
,p_is_query_only=>true
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_item_source_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_prompt=>'Quote Currency'
,p_source=>'QUOTE_CURRENCY'
,p_display_as=>'NATIVE_DISPLAY_ONLY'
,p_begin_on_new_line=>'N'
,p_colspan=>6
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'based_on', 'VALUE',
  'format', 'PLAIN',
  'send_on_page_submit', 'Y',
  'show_line_breaks', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9810276740438121)
,p_name=>'P31_RATE_TYPE'
,p_source_data_type=>'VARCHAR2'
,p_is_query_only=>true
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_item_source_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_prompt=>'Rate Type'
,p_source=>'RATE_TYPE'
,p_display_as=>'NATIVE_DISPLAY_ONLY'
,p_colspan=>6
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'based_on', 'VALUE',
  'format', 'PLAIN',
  'send_on_page_submit', 'Y',
  'show_line_breaks', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9809019160438130)
,p_name=>'P31_SERIES_CODE'
,p_source_data_type=>'NUMBER'
,p_is_primary_key=>true
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_item_source_plug_id=>wwv_flow_imp.id(9808613111438133)
,p_source=>'SERIES_CODE'
,p_display_as=>'NATIVE_HIDDEN'
,p_is_persistent=>'N'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(9189979339077441)
,p_validation_name=>'Validate Active Flag'
,p_static_id=>'validate-active-flag'
,p_validation_sequence=>90
,p_validation=>wwv_flow_string.join(wwv_flow_t_varchar2(
':P31_IS_ACTIVE IS NOT NULL',
'AND :P31_IS_ACTIVE IN (''Y'', ''N'')'))
,p_validation2=>'PLSQL'
,p_validation_type=>'EXPRESSION'
,p_error_message=>'Active status must be Y or N.'
,p_when_button_pressed=>wwv_flow_imp.id(9817463451438080)
,p_associated_item=>wwv_flow_imp.id(9811071682438120)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(9190011494077442)
,p_validation_name=>'Validate Initial Load Days'
,p_static_id=>'validate-initial-load-days'
,p_validation_sequence=>100
,p_validation=>'REGEXP_LIKE(:P31_INITIAL_LOAD_DAYS, ''^[1-9][0-9]{0,3}$'')'
,p_validation2=>'PLSQL'
,p_validation_type=>'EXPRESSION'
,p_error_message=>'Initial Load Days must be an integer between 1 and 9999.'
,p_when_button_pressed=>wwv_flow_imp.id(9817463451438080)
,p_associated_item=>wwv_flow_imp.id(9811452963438119)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(9190141374077443)
,p_validation_name=>'Validate Lookback Days'
,p_static_id=>'validate-lookback-days'
,p_validation_sequence=>110
,p_validation=>'REGEXP_LIKE(:P31_LOOKBACK_DAYS, ''^(0|[1-9][0-9]{0,3})$'')'
,p_validation2=>'PLSQL'
,p_validation_type=>'EXPRESSION'
,p_error_message=>'Lookback Days must be an integer between 0 and 9999.'
,p_when_button_pressed=>wwv_flow_imp.id(9817463451438080)
,p_associated_item=>wwv_flow_imp.id(9811850601438115)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(9819052087438075)
,p_process_sequence=>50
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_CLOSE_WINDOW'
,p_process_name=>'Close Dialog'
,p_static_id=>'close-dialog'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'show_success_messages', 'Y')).to_clob
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when_button_id=>wwv_flow_imp.id(9817463451438080)
,p_internal_uid=>9819052087438075
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(9818251809438078)
,p_process_sequence=>10
,p_process_point=>'BEFORE_HEADER'
,p_region_id=>wwv_flow_imp.id(9808613111438133)
,p_process_type=>'NATIVE_FORM_INIT'
,p_process_name=>'Initialize form Edit Currency Settings'
,p_static_id=>'initialize-form-edit-currency-settings'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'current_row_total_item', '',
  'next_primary_key_items', '',
  'previous_primary_key_items', '')).to_clob
,p_internal_uid=>9818251809438078
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(9818650677438076)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_region_id=>wwv_flow_imp.id(9808613111438133)
,p_process_type=>'NATIVE_FORM_DML'
,p_process_name=>'Process form Edit Currency Settings'
,p_static_id=>'process-form-edit-currency-settings'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'lock_row', 'Y',
  'prevent_lost_updates', 'Y',
  'return_primary_keys_after_insert', 'Y',
  'target_type', 'REGION_SOURCE')).to_clob
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when_button_id=>wwv_flow_imp.id(9817463451438080)
,p_process_success_message=>'Currency settings updated successfully.'
,p_security_scheme=>wwv_flow_imp.id(9806212324540219)
,p_internal_uid=>9818650677438076
);
wwv_flow_imp.component_end;
end;
/
