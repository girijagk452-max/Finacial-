# Revenue & Giving Intelligence (Snowflake)

Reference implementation for an RFP: Stripe + CRM + D365 F&O + bank settlement reconciliation, Snowflake Medallion, Snowpark, finance audit, and Power BI.

**Demo only:** All data is synthetic. Matching assumes a shared `payment_id`, one record per payment per source, same currency, and gross amounts. Real bank deposits can batch payments and deduct fees; **do not use this simplified reconciliation for financial sign-off**.

## Quick start (Snowsight)
1. Use an authorized role and warehouse with database/schema/table/procedure/task privileges.
2. Run `sql/00_setup.sql`, `sql/01_tables.sql`, `sql/02_seed.sql` in order.
3. Run `sql/03_silver.sql` and `sql/04_gold.sql`.
4. Run `sql/05_reconciliation_procedure.sql` then `CALL FUNDRAISING_DW.GOLD.SP_RECONCILE_GIFTS();`.
5. Run `sql/06_quality_checks.sql` and `sql/07_reporting.sql`.
6. Optionally run `sql/08_task.sql`; the task is created **suspended**. Review before resuming.
7. See `tests/test_cases.md` for expected results.

## Expected demo
4 CRM gifts: 3 MATCHED, 1 AMOUNT_MISMATCH (G004, D365 short by 500). All values in synthetic INR.

## Production gaps
No live credentials or connectors. Client must confirm CRM platform, D365 extraction method, bank file delivery, Stripe events, refund/fee/FX rules, batch settlement allocation, retention, RBAC/PII, audit immutability, business approvals, SLAs, contract registry and degraded operations. Never treat this demo as a finance-grade production implementation.

## Directory map
- `sql/`: deployable demo SQL
- `snowpark/`: standalone Snowpark Python reconciliation logic example
- `contracts/`: sample Gold data contract
- `powerbi/`: CFO dashboard specification and DAX examples
- `docs/`: architecture, mapping, dependencies and production checklist
- `tests/`: verification scenarios
- `config/`: environment template
