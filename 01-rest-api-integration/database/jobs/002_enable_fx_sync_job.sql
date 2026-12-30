BEGIN

    DBMS_SCHEDULER.ENABLE(
        name => 'JOB_FX_SYNC_DAILY'
    );

END;
/