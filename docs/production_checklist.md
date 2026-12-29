# Production readiness checklist

- [ ] Finance signs off gift/revenue/settlement definitions and tolerances
- [ ] Map one-to-many payments, payouts, split gifts, partial refunds, chargebacks, FX, and fees
- [ ] Agree source SLAs, delayed-arrival windows, late corrections, period closing
- [ ] Define immutable audit retention, tamper controls, and independent approvals
- [ ] Secure source credentials in approved secret manager
- [ ] Enforce RBAC, PII masking, encryption and data classification
- [ ] Add data-contract checks in CI/CD and registry integration
- [ ] Add Validio checks and alert routing; define gates separately
- [ ] Benchmark Dynamic Tables and decide which transformations qualify
- [ ] Implement transactional or recoverable snapshot publishing
- [ ] Add reconciliation tests for duplicate keys and missing records
- [ ] Set up operational observability, replay, backfill, and degraded operations
- [ ] Validate Power BI performance, access, and semantic definitions
- [ ] Finance and audit sign off before production go-live
