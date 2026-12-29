# Manual verification

After setup and procedure execution:
```sql
SELECT RECON_STATUS, COUNT(*) FROM FUNDRAISING_DW.GOLD.GIFT_RECONCILIATION GROUP BY 1;
```
Expected: MATCHED=3, AMOUNT_MISMATCH=1.

```sql
SELECT GIFT_ID, CRM_AMOUNT-D365_AMOUNT AS VARIANCE
FROM FUNDRAISING_DW.GOLD.GIFT_RECONCILIATION
WHERE RECON_STATUS='AMOUNT_MISMATCH';
```
Expected: G004, 500.00.

```sql
SELECT COUNT(*) FROM FUNDRAISING_DW.AUDIT.RECON_RUN_LOG WHERE STATUS='SUCCESS';
```
Expected: at least 1 after a successful run.

Additional tests to implement: duplicate payment IDs, missing source, null keys, refunds, multi-gift payments, payout batches, currency mismatch, late events, reruns, permission denial and task failure.
