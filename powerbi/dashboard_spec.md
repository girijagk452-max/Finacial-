# CFO Dashboard (proposed)

Connect Power BI to `FUNDRAISING_DW.GOLD` using an approved Snowflake role. Choose Import or DirectQuery after a performance and freshness assessment.

## Pages
1. Executive: total gifts, reconciliation rate, outstanding exception count.
2. Exceptions: payment ID, gift ID, CRM/Stripe/D365/bank amounts, variance.
3. Operations: run timestamps, data freshness, failures and open exceptions.

## Example DAX (table: GIFT_RECONCILIATION)
```dax
Total Gifts = DISTINCTCOUNT(GIFT_RECONCILIATION[GIFT_ID])
Matched Gifts = CALCULATE([Total Gifts], GIFT_RECONCILIATION[RECON_STATUS] = "MATCHED")
Reconciliation Rate = DIVIDE([Matched Gifts], [Total Gifts], 0)
Exception Gifts = CALCULATE([Total Gifts], GIFT_RECONCILIATION[RECON_STATUS] <> "MATCHED")
```

Do not label accounting entries as recognized revenue until Finance approves the accounting rules.
