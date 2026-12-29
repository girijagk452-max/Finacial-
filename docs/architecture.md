# Architecture

Stripe / CRM / D365 F&O / bank -> ingestion adapters (TBD) -> RAW -> BRONZE -> SILVER -> Snowpark reconciliation -> GOLD -> Power BI.

Cross-cutting: registry/semver contracts, data quality, finance audit, security and monitoring.

## RFP dependencies
- MP-A CRM Consolidation: donor/gift identifiers and CRM model
- MP-B D365 Grants: finance/grants mapping
- ID-C Openflow: ingestion patterns and source connector feasibility
- DF-D Schema Registry + Medallion: zones and contracts
- DF-E Power BI Migration: tenant/workspace/semantic models
- SA-C Degraded Operations: outage recovery and reconciliation catch-up

## Production design decisions
- Define payment-to-gift and payout-to-bank cardinalities.
- Separate gross giving, fees, refunds, net settlement, and recognized revenue.
- Use currencies and minor-unit normalization.
- Implement immutable event and reconciliation history, idempotent replays, checkpoints, retries, and exception ownership.
- Preserve ledger journal lines and bank payout allocations rather than forcing one-to-one joins.
- Require source-to-target reconciliation and CFO approval before publishing.
