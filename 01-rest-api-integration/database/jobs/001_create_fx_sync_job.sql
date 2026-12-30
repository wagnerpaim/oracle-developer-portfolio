DECLARE

    v_start_date TIMESTAMP WITH TIME ZONE;

BEGIN

    SELECT SYSTIMESTAMP AT TIME ZONE 'America/Sao_Paulo'
      INTO v_start_date
      FROM dual;

    DBMS_SCHEDULER.CREATE_JOB(

        job_name        => 'JOB_FX_SYNC_DAILY',

        job_type        => 'PLSQL_BLOCK',

        job_action      => '
            BEGIN
                prc_fx_sync_active_series(
                    p_execution_source => ''SCHEDULED''
                );
            END;
        ',

        start_date      => v_start_date,

        repeat_interval => 'FREQ=DAILY;BYHOUR=19;BYMINUTE=0;BYSECOND=0',

        enabled         => FALSE,

        auto_drop       => FALSE,

        comments        => 'Daily synchronization of active exchange rates.'

    );

END;
/