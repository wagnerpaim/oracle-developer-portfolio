prompt --application/pages/page_00021
begin
--   Manifest
--     PAGE: 00021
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
 p_id=>21
,p_name=>'Synchronization Details'
,p_alias=>'SYNCHRONIZATION-DETAILS'
,p_page_mode=>'MODAL'
,p_step_title=>'Synchronization Details'
,p_autocomplete_on_off=>'OFF'
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'.fx-sync-details {',
'    padding: 4px;',
'}',
'',
'.fx-detail-header {',
'    display: flex;',
'    align-items: center;',
'    justify-content: space-between;',
'    padding-bottom: 16px;',
'    margin-bottom: 20px;',
'    border-bottom: 1px solid #e5e7eb;',
'    font-size: 1.5rem;',
'    font-weight: 700;',
'}',
'',
'.fx-detail-status {',
'    padding: 6px 14px;',
'    border-radius: 20px;',
'    font-size: 0.85rem;',
'    font-weight: 700;',
'    background: #f3f4f6;',
'    color: #374151;',
'}',
'',
'.fx-detail-status.success {',
'    background: #dcfce7;',
'    color: #166534;',
'}',
'',
'.fx-detail-status.error {',
'    background: #fee2e2;',
'    color: #991b1b;',
'}',
'',
'.fx-detail-status.running {',
'    background: #dbeafe;',
'    color: #1e40af;',
'}',
'',
'.fx-detail-grid {',
'    display: grid;',
'    grid-template-columns: repeat(2, minmax(0, 1fr));',
'    gap: 18px;',
'    margin-bottom: 24px;',
'}',
'',
'.fx-detail-label {',
'    font-size: 0.8rem;',
'    color: #6b7280;',
'    margin-bottom: 5px;',
'}',
'',
'.fx-detail-value {',
'    font-size: 1rem;',
'    font-weight: 600;',
'    overflow-wrap: anywhere;',
'}',
'',
'.fx-sync-details h3 {',
'    font-size: 1.1rem;',
'    margin: 20px 0 14px;',
'}',
'',
'.fx-statistics-grid {',
'    display: grid;',
'    grid-template-columns: repeat(3, minmax(0, 1fr));',
'    gap: 12px;',
'}',
'',
'.fx-statistics-grid .fx-detail-field {',
'    padding: 16px;',
'    border: 1px solid #e5e7eb;',
'    border-radius: 6px;',
'}',
'',
'.fx-statistics-grid .fx-detail-value {',
'    font-size: 1.5rem;',
'    color: #0f766e;',
'    font-weight: 700;',
'}',
'',
'.fx-error-details {',
'    background: #fef2f2;',
'    border: 1px solid #fecaca;',
'    border-radius: 6px;',
'    padding: 16px;',
'    margin-top: 24px;',
'    color: #991b1b;',
'}',
'',
'.fx-error-details h3 {',
'    margin-top: 0;',
'}',
'',
'.fx-error-details pre {',
'    white-space: pre-wrap;',
'    overflow-wrap: anywhere;',
'    font-size: 0.85rem;',
'    margin-bottom: 0;',
'}',
'',
'@media (max-width: 600px) {',
'    .fx-detail-grid {',
'        grid-template-columns: 1fr;',
'    }',
'',
'    .fx-statistics-grid {',
'        grid-template-columns: repeat(2, minmax(0, 1fr));',
'    }',
'}',
'',
'.fx-statistics-grid {',
'    grid-template-columns: repeat(12, minmax(0, 1fr));',
'}',
'',
'.fx-statistics-grid > .fx-detail-field {',
'    grid-column: span 3;',
'}',
'',
'.fx-statistics-grid > .fx-detail-field:nth-child(-n+3) {',
'    grid-column: span 4;',
'}',
'',
'@media (max-width: 600px) {',
'    .fx-statistics-grid {',
'        grid-template-columns: repeat(2, minmax(0, 1fr));',
'    }',
'',
'    .fx-statistics-grid > .fx-detail-field,',
'    .fx-statistics-grid > .fx-detail-field:nth-child(-n+3) {',
'        grid-column: span 1;',
'    }',
'}'))
,p_step_template=>2103835248774687739
,p_page_template_options=>'#DEFAULT#'
,p_dialog_width=>'900'
,p_dialog_max_width=>'1100'
,p_dialog_resizable=>'Y'
,p_protection_level=>'C'
,p_page_component_map=>'25'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9189597387077437)
,p_plug_name=>'Dialog Buttons'
,p_static_id=>'dialog-buttons'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>2129856781885180476
,p_plug_display_sequence=>20
,p_plug_display_point=>'REGION_POSITION_03'
,p_plug_item_display_point=>'ABOVE'
,p_location=>null
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9189245099077434)
,p_plug_name=>'Execution Details'
,p_static_id=>'execution-details'
,p_region_template_options=>'#DEFAULT#:t-Region--scrollBody'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_location=>null
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9189496051077436)
,p_plug_name=>'Synchronization Summary'
,p_static_id=>'synchronization-summary'
,p_parent_plug_id=>wwv_flow_imp.id(9189245099077434)
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>4504868307683981366
,p_plug_display_sequence=>10
,p_plug_display_point=>'SUB_REGIONS'
,p_plug_item_display_point=>'ABOVE'
,p_location=>null
,p_function_body_language=>'PLSQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'DECLARE',
'    l_html         CLOB;',
'    l_status_class VARCHAR2(20);',
'    l_found        BOOLEAN := FALSE;',
'',
'    PROCEDURE add_field(',
'        p_label IN VARCHAR2,',
'        p_value IN VARCHAR2',
'    ) IS',
'    BEGIN',
'        l_html := l_html ||',
'            ''<div class="fx-detail-field">'' ||',
'                ''<div class="fx-detail-label">'' ||',
'                    apex_escape.html(p_label) ||',
'                ''</div>'' ||',
'                ''<div class="fx-detail-value">'' ||',
unistr('                    apex_escape.html(NVL(p_value, ''\2014'')) ||'),
'                ''</div>'' ||',
'            ''</div>'';',
'    END add_field;',
'',
'BEGIN',
'    l_html := TO_CLOB(''<div class="fx-sync-details">'');',
'',
'    FOR r IN (',
'        SELECT l.*,',
'               CASE',
'                   WHEN l.series_code IS NULL THEN',
'                       ''Not specified''',
'                   WHEN c.series_code IS NULL THEN',
'                       ''Unregistered series''',
'                   ELSE',
'                       c.base_currency || '' / '' ||',
'                       c.quote_currency',
'               END AS currency_pair,',
'               TO_CHAR(',
'                   l.started_at AT TIME ZONE ''America/Sao_Paulo'',',
'                   ''YYYY-MM-DD HH24:MI:SS''',
'               ) AS started_at_sp,',
'               TO_CHAR(',
'                   l.finished_at AT TIME ZONE ''America/Sao_Paulo'',',
'                   ''YYYY-MM-DD HH24:MI:SS''',
'               ) AS finished_at_sp,',
'               ROUND(',
'                   EXTRACT(DAY FROM',
'                       (l.finished_at - l.started_at)) * 86400 +',
'                   EXTRACT(HOUR FROM',
'                       (l.finished_at - l.started_at)) * 3600 +',
'                   EXTRACT(MINUTE FROM',
'                       (l.finished_at - l.started_at)) * 60 +',
'                   EXTRACT(SECOND FROM',
'                       (l.finished_at - l.started_at)),',
'                   3',
'               ) AS duration_seconds',
'          FROM fx_sync_log l',
'          LEFT JOIN fx_currency_series c',
'            ON c.series_code = l.series_code',
'         WHERE l.log_id = TO_NUMBER(',
'                   :P21_LOG_ID DEFAULT NULL ON CONVERSION ERROR',
'               )',
'    ) LOOP',
'',
'        l_found := TRUE;',
'',
'        l_status_class :=',
'            CASE r.status',
'                WHEN ''SUCCESS'' THEN ''success''',
'                WHEN ''ERROR''   THEN ''error''',
'                WHEN ''RUNNING'' THEN ''running''',
'                ELSE ''unknown''',
'            END;',
'',
'        -- Execution header',
'',
'        l_html := l_html ||',
'            ''<div class="fx-detail-header">'' ||',
'                ''<span>Log #'' ||',
'                    apex_escape.html(TO_CHAR(r.log_id)) ||',
'                ''</span>'' ||',
'                ''<span class="fx-detail-status '' ||',
'                    l_status_class || ''">'' ||',
'                    apex_escape.html(r.status) ||',
'                ''</span>'' ||',
'            ''</div>'';',
'',
'        -- Execution details',
'',
'        l_html := l_html || ''<div class="fx-detail-grid">'';',
'',
'        add_field(''Currency Pair'', r.currency_pair);',
'        add_field(''BCB Series Code'', TO_CHAR(r.series_code));',
'        add_field(''Sync Mode'', r.sync_mode);',
'        add_field(''Execution Source'', r.execution_source);',
unistr('        add_field(''Started At (S\00E3o Paulo)'', r.started_at_sp);'),
unistr('        add_field(''Finished At (S\00E3o Paulo)'', r.finished_at_sp);'),
'',
'        add_field(',
'            ''Requested From Date'',',
'            TO_CHAR(r.requested_from_date, ''YYYY-MM-DD'')',
'        );',
'',
'        add_field(',
'            ''Requested To Date'',',
'            TO_CHAR(r.requested_to_date, ''YYYY-MM-DD'')',
'        );',
'',
'        add_field(',
'            ''Duration'',',
'            CASE',
'                WHEN r.duration_seconds IS NOT NULL THEN',
'                    TO_CHAR(',
'                        r.duration_seconds,',
'                        ''FM999999990D000'',',
'                        ''NLS_NUMERIC_CHARACTERS=''''.,''''''',
'                    ) || '' seconds''',
'            END',
'        );',
'',
'        l_html := l_html || ''</div>'';',
'',
'        -- Processing statistics',
'',
'        l_html := l_html ||',
'            ''<h3>Processing Statistics</h3>'' ||',
'            ''<div class="fx-statistics-grid">'';',
'',
'        add_field(''HTTP Status'', TO_CHAR(r.http_status));',
'        add_field(''HTTP Requests'', TO_CHAR(r.http_requests));',
'        add_field(''Pages Processed'', TO_CHAR(r.pages_processed));',
'        add_field(''Records Received'', TO_CHAR(r.records_received));',
'        add_field(''Records Inserted'', TO_CHAR(r.records_inserted));',
'        add_field(''Records Updated'', TO_CHAR(r.records_updated));',
'        add_field(''Records Unchanged'', TO_CHAR(r.records_unchanged));',
'',
'        l_html := l_html || ''</div>'';',
'',
'        -- Error details (administrators only)',
'',
'        IF r.error_message IS NOT NULL THEN',
'',
'            l_html := l_html ||',
'                ''<div class="fx-error-details">'' ||',
'                    ''<h3>Error Details</h3>'';',
'',
'            IF apex_authorization.is_authorized(',
'                p_authorization_name => ''FX Administration Rights''',
'            ) THEN',
'',
'                l_html := l_html ||',
'                    ''<pre>'' ||',
'                        apex_escape.html(r.error_message) ||',
'                    ''</pre>'';',
'',
'            ELSE',
'',
'                l_html := l_html ||',
'                    ''<p>Technical error details are restricted '' ||',
'                    ''to authorized administrators.</p>'';',
'',
'            END IF;',
'',
'            l_html := l_html || ''</div>'';',
'',
'        END IF;',
'',
'    END LOOP;',
'',
'    IF NOT l_found THEN',
'        l_html := l_html ||',
'            ''<p>Synchronization log not found.</p>'';',
'    END IF;',
'',
'    l_html := l_html || ''</div>'';',
'',
'    RETURN l_html;',
'END;'))
,p_lazy_loading=>false
,p_plug_source_type=>'NATIVE_DYNAMIC_CONTENT'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(9189642972077438)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(9189597387077437)
,p_button_name=>'CLOSE'
,p_static_id=>'close'
,p_show_as_disabled=>false
,p_button_action=>'DEFINED_BY_DA'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Close'
,p_button_position=>'CLOSE'
,p_warn_on_unsaved_changes=>null
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(9189366177077435)
,p_name=>'P21_LOG_ID'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(9189245099077434)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(9189764502077439)
,p_name=>'Close Dialog'
,p_static_id=>'close-dialog'
,p_event_sequence=>10
,p_triggering_element_type=>'BUTTON'
,p_triggering_button_id=>wwv_flow_imp.id(9189642972077438)
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'click'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(9189867860077440)
,p_event_id=>wwv_flow_imp.id(9189764502077439)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_name=>'Close Synchronization Details Dialog'
,p_static_id=>'native-dialog-cancel'
,p_action=>'NATIVE_DIALOG_CANCEL'
);
wwv_flow_imp.component_end;
end;
/
