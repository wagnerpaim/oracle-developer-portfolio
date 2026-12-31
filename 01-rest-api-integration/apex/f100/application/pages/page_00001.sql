prompt --application/pages/page_00001
begin
--   Manifest
--     PAGE: 00001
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
 p_id=>1
,p_name=>'Dashboard'
,p_alias=>'HOME'
,p_step_title=>'Dashboard'
,p_autocomplete_on_off=>'OFF'
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Exchange rate cards */',
'.fx-rate-value {',
'    font-size: 2rem;',
'    font-weight: 700;',
'    color: #0f766e;',
'    line-height: 1.3;',
'    font-variant-numeric: tabular-nums;',
'}',
'',
'/* Operational indicators */',
'.fx-kpi-value {',
'    font-size: 1.5rem;',
'    font-weight: 700;',
'    line-height: 1.4;',
'    overflow-wrap: anywhere;',
'    font-variant-numeric: tabular-nums;',
'}',
'',
'/* Dynamic status colors */',
'.fx-kpi-value[data-status="SUCCESS"] {',
'    color: #15803d;',
'}',
'',
'.fx-kpi-value[data-status="ERROR"],',
'.fx-kpi-value[data-status="BROKEN"] {',
'    color: #dc2626;',
'}',
'',
'.fx-kpi-value[data-status="SCHEDULED"],',
'.fx-kpi-value[data-status="RUNNING"] {',
'    color: #1d4ed8;',
'}',
'',
'.fx-kpi-value[data-status="DISABLED"] {',
'    color: #b45309;',
'}',
'',
'.fx-kpi-value[data-status="NO DATA"],',
'.fx-kpi-value[data-status="NOT CONFIGURED"] {',
'    color: #64748b;',
'}',
'',
'/* Responsive typography */',
'@media (max-width: 600px) {',
'    .fx-rate-value {',
'        font-size: 1.5rem;',
'    }',
'',
'    .fx-kpi-value {',
'        font-size: 1.25rem;',
'    }',
'}',
'',
'.fx-data-source {',
'    font-size: 12px;',
'    color: #64748b;',
'    margin: 12px 16px;',
'}'))
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_page_component_map=>'13'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9182020594097427)
,p_plug_name=>'Exchange Rate Monitor'
,p_static_id=>'exchange-rate-monitor'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>2677445476673898083
,p_plug_display_sequence=>10
,p_plug_display_point=>'REGION_POSITION_01'
,p_plug_item_display_point=>'ABOVE'
,p_plug_query_num_rows=>15
,p_region_image=>'#APP_FILES#icons/app-icon-512.png'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9186192207077403)
,p_plug_name=>'Exchange Rate Trends'
,p_static_id=>'exchange-rate-trends'
,p_title=>unistr('Exchange Rate Trends \2014 Last 30 Days')
,p_region_template_options=>'#DEFAULT#:t-Region--scrollBody'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>20
,p_plug_item_display_point=>'ABOVE'
,p_location=>null
,p_plug_source_type=>'NATIVE_JET_CHART'
,p_plug_footer=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<p class="fx-data-source">',
unistr('    Source: Central Bank of Brazil (BCB) \2014 Time Series Management System (SGS).'),
'</p>'))
);
wwv_flow_imp_page.create_jet_chart(
 p_id=>wwv_flow_imp.id(9186298112077404)
,p_region_id=>wwv_flow_imp.id(9186192207077403)
,p_chart_type=>'line'
,p_height=>'400'
,p_lazy_loading=>false
,p_animation_on_display=>'auto'
,p_animation_on_data_change=>'auto'
,p_orientation=>'vertical'
,p_data_cursor=>'auto'
,p_data_cursor_behavior=>'auto'
,p_hide_and_show_behavior=>'withRescale'
,p_hover_behavior=>'dim'
,p_stack=>'off'
,p_connect_nulls=>'Y'
,p_sorting=>'label-asc'
,p_fill_multi_series_gaps=>true
,p_zoom_and_scroll=>'off'
,p_tooltip_rendered=>'Y'
,p_show_series_name=>true
,p_show_group_name=>true
,p_show_value=>true
,p_legend_rendered=>'on'
,p_legend_position=>'bottom'
,p_time_axis_type=>'enabled'
,p_javascript_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'function(options) {',
'    const currencyColors = {',
'        "USD/BRL": "#0F766E",',
'        "EUR/BRL": "#D97706"',
'    };',
'',
'    options.dataFilter = function(data) {',
'        (data.series || []).forEach(function(series) {',
'            const currency = String(',
'                series.name || series.id || ""',
'            ).replace(/\s+/g, "");',
'',
'            if (currencyColors[currency]) {',
'                series.color = currencyColors[currency];',
'            }',
'        });',
'',
'        return data;',
'    };',
'',
'    return options;',
'}'))
);
wwv_flow_imp_page.create_jet_chart_series(
 p_id=>wwv_flow_imp.id(9186330172077405)
,p_chart_id=>wwv_flow_imp.id(9186298112077404)
,p_static_id=>'currency-rates'
,p_seq=>10
,p_name=>'Currency Rates'
,p_data_source_type=>'SQL'
,p_data_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'WITH date_reference AS (',
'    SELECT TRUNC(',
'               CAST(',
'                   (SYSTIMESTAMP AT TIME ZONE ''America/Sao_Paulo'')',
'                   AS DATE',
'               )',
'           ) AS today',
'      FROM dual',
')',
'SELECT c.base_currency || '' / '' ||',
'       c.quote_currency AS currency_pair,',
'       r.rate_date,',
'       r.rate_value',
'  FROM fx_exchange_rate r',
'  JOIN fx_currency_series c',
'    ON c.series_code = r.series_code',
' CROSS JOIN date_reference d',
' WHERE c.is_active = ''Y''',
'   AND c.quote_currency = ''BRL''',
'   AND c.rate_type = ''SELL''',
'   AND r.rate_date BETWEEN d.today - 29 AND d.today',
' ORDER BY r.rate_date,',
'          c.series_code'))
,p_series_name_column_name=>'CURRENCY_PAIR'
,p_items_value_column_name=>'RATE_VALUE'
,p_items_label_column_name=>'RATE_DATE'
,p_line_style=>'solid'
,p_line_type=>'auto'
,p_marker_rendered=>'auto'
,p_marker_shape=>'auto'
,p_assigned_to_y2=>'off'
,p_items_label_rendered=>false
);
wwv_flow_imp_page.create_jet_chart_axis(
 p_id=>wwv_flow_imp.id(9186472483077406)
,p_chart_id=>wwv_flow_imp.id(9186298112077404)
,p_static_id=>'x'
,p_axis=>'x'
,p_is_rendered=>'on'
,p_title=>'Date'
,p_format_scaling=>'auto'
,p_scaling=>'linear'
,p_baseline_scaling=>'zero'
,p_major_tick_rendered=>'on'
,p_minor_tick_rendered=>'auto'
,p_tick_label_rendered=>'on'
,p_tick_label_rotation=>'auto'
,p_tick_label_position=>'outside'
);
wwv_flow_imp_page.create_jet_chart_axis(
 p_id=>wwv_flow_imp.id(9186589330077407)
,p_chart_id=>wwv_flow_imp.id(9186298112077404)
,p_static_id=>'y'
,p_axis=>'y'
,p_is_rendered=>'on'
,p_title=>'Exchange Rate (BRL)'
,p_format_type=>'decimal'
,p_decimal_places=>2
,p_format_scaling=>'none'
,p_scaling=>'linear'
,p_baseline_scaling=>'min'
,p_position=>'auto'
,p_major_tick_rendered=>'on'
,p_minor_tick_rendered=>'auto'
,p_tick_label_rendered=>'on'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9185907697077401)
,p_plug_name=>'Latest Exchange Rates'
,p_static_id=>'latest-exchange-rates'
,p_title=>'Latest Exchange Rates'
,p_region_template_options=>'#DEFAULT#:t-CardsRegion--hideHeader js-addHiddenHeadingRoleDesc'
,p_plug_template=>2076152157930740558
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_query_type=>'SQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'WITH latest_rates AS (',
'    SELECT series_code,',
'           rate_date,',
'           rate_value,',
'           ROW_NUMBER() OVER (',
'               PARTITION BY series_code',
'               ORDER BY rate_date DESC',
'           ) AS rn',
'      FROM fx_exchange_rate',
')',
'SELECT c.series_code,',
'',
'       CASE c.base_currency',
'           WHEN ''USD'' THEN ''fa fa-usd''',
'           WHEN ''EUR'' THEN ''fa fa-eur''',
'           ELSE ''fa fa-exchange''',
'       END AS card_icon,',
'',
'       c.base_currency || '' / '' ||',
'       c.quote_currency AS card_title,',
'',
'       CASE c.rate_type',
'           WHEN ''SELL'' THEN ''Selling rate''',
'           WHEN ''BUY''  THEN ''Buying rate''',
'       END AS card_subtitle,',
'',
'       CASE',
'           WHEN r.rate_value IS NOT NULL THEN',
'               c.quote_currency || '' '' ||',
'               TO_CHAR(',
'                   r.rate_value,',
'                   ''FM9999999990D0000'',',
'                   ''NLS_NUMERIC_CHARACTERS=''''.,''''''',
'               )',
'           ELSE',
'               ''Not available''',
'       END AS card_value,',
'',
'       COALESCE(',
'           TO_CHAR(',
'               r.rate_date,',
'               ''DD Mon YYYY'',',
'               ''NLS_DATE_LANGUAGE=English''',
'           ),',
'           ''No data available''',
'       ) AS card_date',
'',
'  FROM fx_currency_series c',
'',
'  LEFT JOIN latest_rates r',
'    ON r.series_code = c.series_code',
'   AND r.rn = 1',
'',
' WHERE c.is_active = ''Y''',
'',
' ORDER BY c.series_code'))
,p_lazy_loading=>false
,p_plug_source_type=>'NATIVE_CARDS'
,p_plug_query_num_rows_type=>'SCROLL'
,p_show_total_row_count=>false
);
wwv_flow_imp_page.create_card(
 p_id=>wwv_flow_imp.id(9186033563077402)
,p_region_id=>wwv_flow_imp.id(9185907697077401)
,p_layout_type=>'GRID'
,p_grid_column_count=>2
,p_title_adv_formatting=>false
,p_title_column_name=>'CARD_TITLE'
,p_sub_title_adv_formatting=>false
,p_sub_title_column_name=>'CARD_SUBTITLE'
,p_body_adv_formatting=>true
,p_body_html_expr=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<span class="fx-rate-value">',
'    &CARD_VALUE!HTML.',
'</span>'))
,p_second_body_adv_formatting=>false
,p_second_body_column_name=>'CARD_DATE'
,p_icon_source_type=>'DYNAMIC_CLASS'
,p_icon_class_column_name=>'CARD_ICON'
,p_icon_position=>'START'
,p_media_adv_formatting=>false
,p_pk1_column_name=>'SERIES_CODE'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(9186660877077408)
,p_plug_name=>'Operational Overview'
,p_static_id=>'operational-overview'
,p_title=>'Operational Overview'
,p_region_template_options=>'#DEFAULT#:t-CardsRegion--hideHeader js-addHiddenHeadingRoleDesc'
,p_plug_template=>2076152157930740558
,p_plug_display_sequence=>15
,p_plug_item_display_point=>'ABOVE'
,p_query_type=>'SQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'WITH last_sync AS (',
'    SELECT log_id,',
'           status,',
'           finished_at',
'      FROM fx_sync_log',
'     ORDER BY log_id DESC',
'     FETCH FIRST 1 ROW ONLY',
'),',
'job_info AS (',
'    SELECT enabled,',
'           state,',
'           next_run_date',
'      FROM user_scheduler_jobs',
'     WHERE job_name = ''JOB_FX_SYNC_DAILY''',
')',
'SELECT 1 AS card_id,',
'       ''Active Currency Series'' AS card_title,',
'       TO_CHAR(COUNT(*)) AS card_value,',
'       ''Active BCB series'' AS card_detail,',
'       ''fa fa-exchange'' AS card_icon',
'  FROM fx_currency_series',
' WHERE is_active = ''Y''',
'',
'UNION ALL',
'',
'SELECT 2,',
'       ''Stored Exchange Rates'',',
'       TO_CHAR(COUNT(*)),',
'       ''Historical records'',',
'       ''fa fa-database''',
'  FROM fx_exchange_rate',
'',
'UNION ALL',
'',
'SELECT 3,',
'       ''Latest Sync Attempt'',',
'       NVL(s.status, ''NO DATA''),',
'       CASE',
'           WHEN s.log_id IS NOT NULL THEN',
'               ''Log #'' || s.log_id || '' - '' ||',
'               TO_CHAR(',
'                   (s.finished_at AT TIME ZONE',
'                       ''America/Sao_Paulo''),',
'                   ''DD Mon YYYY HH24:MI'',',
'                   ''NLS_DATE_LANGUAGE=English''',
'               )',
'           ELSE',
'               ''No synchronization recorded''',
'       END,',
'       CASE s.status',
'           WHEN ''SUCCESS'' THEN ''fa fa-check-circle''',
'           WHEN ''ERROR'' THEN ''fa fa-exclamation-circle''',
'           ELSE ''fa fa-refresh''',
'       END',
'  FROM dual',
'  LEFT JOIN last_sync s',
'    ON 1 = 1',
'',
'UNION ALL',
'',
'SELECT 4,',
'       ''Daily Synchronization'',',
'       NVL(j.state, ''NOT CONFIGURED''),',
'       CASE',
'           WHEN j.enabled = ''TRUE''',
'                AND j.next_run_date IS NOT NULL THEN',
'               ''Next run: '' ||',
'               TO_CHAR(',
'                   (j.next_run_date AT TIME ZONE',
'                       ''America/Sao_Paulo''),',
'                   ''DD Mon YYYY HH24:MI'',',
'                   ''NLS_DATE_LANGUAGE=English''',
'               )',
'           WHEN j.enabled = ''FALSE'' THEN',
'               ''Scheduler job disabled''',
'           WHEN j.enabled = ''TRUE'' THEN',
'               ''Scheduler job enabled''',
'           ELSE',
'               ''Scheduler job not found''',
'       END,',
'       ''fa fa-calendar''',
'  FROM dual',
'  LEFT JOIN job_info j',
'    ON 1 = 1',
'',
'ORDER BY card_id'))
,p_lazy_loading=>false
,p_plug_source_type=>'NATIVE_CARDS'
,p_plug_query_num_rows_type=>'SCROLL'
,p_show_total_row_count=>false
);
wwv_flow_imp_page.create_card(
 p_id=>wwv_flow_imp.id(9186762963077409)
,p_region_id=>wwv_flow_imp.id(9186660877077408)
,p_layout_type=>'GRID'
,p_grid_column_count=>4
,p_title_adv_formatting=>false
,p_title_column_name=>'CARD_TITLE'
,p_sub_title_adv_formatting=>false
,p_body_adv_formatting=>true
,p_body_html_expr=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<span class="fx-kpi-value"',
'      data-status="&CARD_VALUE!ATTR.">',
'    &CARD_VALUE!HTML.',
'</span>'))
,p_second_body_adv_formatting=>false
,p_second_body_column_name=>'CARD_DETAIL'
,p_icon_source_type=>'DYNAMIC_CLASS'
,p_icon_class_column_name=>'CARD_ICON'
,p_icon_position=>'START'
,p_media_adv_formatting=>false
,p_pk1_column_name=>'CARD_ID'
);
wwv_flow_imp.component_end;
end;
/
