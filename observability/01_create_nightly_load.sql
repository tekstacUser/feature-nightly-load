-- Lab 7: Snowflake Trail observability
-- Feature branch: feature/nightly-load


CREATE OR REPLACE PROCEDURE ACME_LAB.OPS.NIGHTLY_LOAD(
    P_FORCE_FAILURE BOOLEAN
)
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS OWNER
AS
$$
DECLARE
    V_FORCE_VALUE NUMBER;
BEGIN
    -- STEP 1: Start logging
    SYSTEM$LOG_INFO(
        'NIGHTLY_LOAD|STEP=1|STATUS=STARTED'
    );

    -- Insert audit evidence
    INSERT INTO ACME_LAB.OPS.NIGHTLY_LOAD_AUDIT
        (RUN_TS, EXECUTED_BY, RUN_LABEL)
    VALUES
        (
            CURRENT_TIMESTAMP(),
            CURRENT_USER(),
            'STEP_2_AUDIT_INSERT'
        );

    -- STEP 2: Audit completed
    SYSTEM$LOG_INFO(
        'NIGHTLY_LOAD|STEP=2|STATUS=AUDIT_ROW_INSERTED'
    );

    -- Controlled failure for testing
    IF (P_FORCE_FAILURE) THEN
        SELECT 1 / 0 INTO :V_FORCE_VALUE;
    END IF;

    -- STEP 3: Complete
    SYSTEM$LOG_INFO(
        'NIGHTLY_LOAD|STEP=3|STATUS=COMPLETED'
    );

    RETURN 'SUCCESS: NIGHTLY_LOAD completed';

EXCEPTION
    WHEN OTHER THEN
        SYSTEM$LOG_ERROR(
            'NIGHTLY_LOAD|STEP=2|STATUS=FAILED|ERROR='
            || SQLERRM
        );

        RETURN 'FAILED: ' || SQLERRM;
END;
$$;
