# Proposed source mapping

| Source | Key | Core fields | Target |
|---|---|---|---|
| Stripe | payment intent / charge / event ID | gross amount, currency, status, fees, payout ID | Raw -> Silver payments |
| CRM | gift ID | donor, designation, gift date, payment reference | Raw -> Silver gifts |
| D365 F&O | legal entity + journal/voucher/line | posting date, ledger amount, currency, account | Raw -> Silver accounting |
| Bank | statement + line ID | value date, reference, amount, currency | Raw -> Silver settlements |

Confirm whether D365 data is exposed through Dataverse, APIs, exports, or another approved integration. Confirm actual CRM platform. No live connector is implemented here.
