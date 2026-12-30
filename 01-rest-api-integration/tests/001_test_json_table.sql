SELECT jt.series_code,
       TO_DATE(jt.rate_date, 'YYYY-MM-DD') AS rate_date,
       jt.rate_value
  FROM JSON_TABLE(
       '{
           "value": [
               {
                   "CodigoSerie": 1,
                   "Data": "2026-12-30",
                   "DataFim": null,
                   "Valor": 5.6768
               },
               {
                   "CodigoSerie": 1,
                   "Data": "2026-12-29",
                   "DataFim": null,
                   "Valor": 5.6797
               },
               {
                   "CodigoSerie": 1,
                   "Data": "2026-12-28",
                   "DataFim": null,
                   "Valor": 5.6691
               }
           ]
       }',
       '$.value[*]'
       ERROR ON ERROR
       COLUMNS (
           series_code NUMBER       PATH '$.CodigoSerie',
           rate_date   VARCHAR2(10) PATH '$.Data',
           rate_value  NUMBER       PATH '$.Valor'
       )
  ) jt;