-- Demo-only snapshot plus append-only history. Assumes one row per payment in each source.
CREATE OR REPLACE PROCEDURE FUNDRAISING_DW.GOLD.SP_RECONCILE_GIFTS()
RETURNS VARCHAR
LANGUAGE PYTHON
RUNTIME_VERSION = '3.11'
PACKAGES = ('snowflake-snowpark-python')
HANDLER = 'main'
EXECUTE AS OWNER
AS
$$
import uuid

def main(session):
    run_id = str(uuid.uuid4())
    # Build a new snapshot in a temp table, then publish. This is a demo, not atomic multi-table finance posting.
    try:
        session.sql("""CREATE OR REPLACE TEMPORARY TABLE TMP_GIFT_RECON AS
        SELECT C.GIFT_ID, C.PAYMENT_ID, C.GIFT_AMOUNT AS CRM_AMOUNT,
               S.AMOUNT AS STRIPE_AMOUNT, D.ACCOUNTING_AMOUNT AS D365_AMOUNT,
               B.SETTLEMENT_AMOUNT AS BANK_AMOUNT,
               CASE WHEN S.PAYMENT_ID IS NULL OR D.PAYMENT_ID IS NULL OR B.PAYMENT_ID IS NULL
                    THEN 'MISSING_RECORD'
                    WHEN C.GIFT_AMOUNT = S.AMOUNT AND C.GIFT_AMOUNT = D.ACCOUNTING_AMOUNT
                     AND C.GIFT_AMOUNT = B.SETTLEMENT_AMOUNT THEN 'MATCHED'
                    ELSE 'AMOUNT_MISMATCH' END AS RECON_STATUS
        FROM FUNDRAISING_DW.SILVER.CRM_GIFTS C
        LEFT JOIN FUNDRAISING_DW.SILVER.STRIPE_PAYMENTS S ON C.PAYMENT_ID=S.PAYMENT_ID
        LEFT JOIN FUNDRAISING_DW.SILVER.D365_ENTRIES D ON C.PAYMENT_ID=D.PAYMENT_ID
        LEFT JOIN FUNDRAISING_DW.SILVER.BANK_SETTLEMENTS B ON C.PAYMENT_ID=B.PAYMENT_ID""").collect()
        counts = session.sql("""SELECT COUNT(*), COUNT_IF(RECON_STATUS='MATCHED'),
          COUNT_IF(RECON_STATUS='AMOUNT_MISMATCH'), COUNT_IF(RECON_STATUS='MISSING_RECORD')
          FROM TMP_GIFT_RECON""").collect()[0]
        # Use Snowpark DataFrame writes rather than interpolating values into SQL.
        session.sql("TRUNCATE TABLE FUNDRAISING_DW.GOLD.GIFT_RECONCILIATION").collect()
        session.sql("""INSERT INTO FUNDRAISING_DW.GOLD.GIFT_RECONCILIATION
          SELECT ?, GIFT_ID, PAYMENT_ID, CRM_AMOUNT, STRIPE_AMOUNT, D365_AMOUNT,
                 BANK_AMOUNT, RECON_STATUS, CURRENT_TIMESTAMP() FROM TMP_GIFT_RECON""", params=[run_id]).collect()
        session.sql("""INSERT INTO FUNDRAISING_DW.AUDIT.RECON_DETAIL_HISTORY
          SELECT RUN_ID, GIFT_ID, PAYMENT_ID, RECON_STATUS, CRM_AMOUNT,
                 STRIPE_AMOUNT, D365_AMOUNT, BANK_AMOUNT, CURRENT_TIMESTAMP()
          FROM FUNDRAISING_DW.GOLD.GIFT_RECONCILIATION""").collect()
        session.sql("""INSERT INTO FUNDRAISING_DW.AUDIT.RECON_RUN_LOG
          SELECT ?, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP(), ?, ?, ?, ?, 'SUCCESS', NULL""",
          params=[run_id, int(counts[0]), int(counts[1] or 0), int(counts[2] or 0), int(counts[3] or 0)]).collect()
        return 'SUCCESS: ' + run_id
    except Exception as e:
        # Errors are returned to caller; operational monitoring must alert on failure.
        return 'FAILED: ' + str(e)[:500]
$$;
