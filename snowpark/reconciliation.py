"""Standalone Snowpark transformation for exploration, not production settlement logic."""
from snowflake.snowpark import Session
from snowflake.snowpark.functions import col, when, lit

def reconcile(session: Session):
    c = session.table('FUNDRAISING_DW.SILVER.CRM_GIFTS').alias('C')
    s = session.table('FUNDRAISING_DW.SILVER.STRIPE_PAYMENTS').alias('S')
    d = session.table('FUNDRAISING_DW.SILVER.D365_ENTRIES').alias('D')
    b = session.table('FUNDRAISING_DW.SILVER.BANK_SETTLEMENTS').alias('B')
    joined = (c.join(s, col('C.PAYMENT_ID') == col('S.PAYMENT_ID'), 'left')
                .join(d, col('C.PAYMENT_ID') == col('D.PAYMENT_ID'), 'left')
                .join(b, col('C.PAYMENT_ID') == col('B.PAYMENT_ID'), 'left'))
    return joined.select(col('C.GIFT_ID').alias('GIFT_ID'),
        col('C.PAYMENT_ID').alias('PAYMENT_ID'),
        col('C.GIFT_AMOUNT').alias('CRM_AMOUNT'),
        col('S.AMOUNT').alias('STRIPE_AMOUNT'),
        col('D.ACCOUNTING_AMOUNT').alias('D365_AMOUNT'),
        col('B.SETTLEMENT_AMOUNT').alias('BANK_AMOUNT'),
        when(col('S.PAYMENT_ID').is_null() | col('D.PAYMENT_ID').is_null() | col('B.PAYMENT_ID').is_null(), lit('MISSING_RECORD'))
        .when((col('C.GIFT_AMOUNT') == col('S.AMOUNT')) & (col('C.GIFT_AMOUNT') == col('D.ACCOUNTING_AMOUNT')) & (col('C.GIFT_AMOUNT') == col('B.SETTLEMENT_AMOUNT')), lit('MATCHED'))
        .otherwise(lit('AMOUNT_MISMATCH')).alias('RECON_STATUS'))
