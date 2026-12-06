# Data Quality Rule Catalog: Payments Data Quality and Lineage

**Owner:** Aditya Bandal, Business Analyst
**Version:** 1.0 | **Date:** December 6, 2026
**Related:** [Profiling notes](profiling_notes.md) | [Project charter](01_charter.md) | Jira epic PDQ-3

> Personal portfolio project using public synthetic data for a fictional bank (Northbridge Bank).

## 1. Purpose
This catalog defines every data quality (DQ) rule applied to Northbridge Bank's payment data, from raw files to the reporting mart. Each rule traces back to a profiling finding (PF-xx) or requirement, and forward to the automated dbt test that enforces it. Rules run on every `dbt build`; a failing critical rule stops downstream models from building.

## 2. DQ dimensions used
| Dimension | Question it answers |
|---|---|
| Completeness | Is required data present (no missing values or records)? |
| Uniqueness | Is each record or key recorded only once? |
| Validity | Do values conform to allowed formats, types and lists? |
| Consistency | Do related fields agree with each other? |
| Referential integrity | Do references point to records that exist? |
| Accuracy / reconciliation | Do values agree with a trusted reference or with each other across systems? |
| Reasonableness | Are values within a believable range? |
| Timeliness | Is data complete for the period being reported? |

## 3. Severity levels
- **Critical:** must pass 100%. Failure stops the build (dbt `error`). Reports are not published.
- **Warning:** failures are logged and reviewed but do not stop the build (dbt `warn`). Used for known source issues that are flagged, not fixed.

## 4. Rule catalog

| Rule ID | Rule | Dimension | Table.column | Logic (fails when) | Threshold | Severity | Owner | Source | Enforced by | Status |
|---|---|---|---|---|---|---|---|---|---|---|
| DQ-01 | Transaction ID is unique | Uniqueness | stg_transactions, fct_payments .transaction_id | `count(*) > count(distinct transaction_id)` | 100% | Critical | Data Engineering Lead | Staging design | `unique_stg_transactions_transaction_id`, `unique_fct_payments_transaction_id` | Automated |
| DQ-02 | Transaction ID is populated | Completeness | stg_transactions, fct_payments .transaction_id | `transaction_id is null` | 100% | Critical | Data Engineering Lead | Staging design | `not_null_stg_transactions_transaction_id`, `not_null_fct_payments_transaction_id` | Automated |
| DQ-03 | Sending bank code is valid | Validity | stg_transactions.from_bank_id | `try_cast(from_bank as integer) is null` | 100% | Critical | Data Engineering Lead | PF-02 | `not_null_stg_transactions_from_bank_id` | Automated |
| DQ-04 | Receiving bank code is valid | Validity | stg_transactions.to_bank_id | `try_cast(to_bank as integer) is null` | 100% | Critical | Data Engineering Lead | PF-02 | `not_null_stg_transactions_to_bank_id` | Automated |
| DQ-05 | Amount paid is populated | Completeness | stg_transactions.amount_paid | `amount_paid is null` | 100% | Critical | Finance Reporting Lead | PF-09 | `not_null_stg_transactions_amount_paid` | Automated |
| DQ-06 | Payment format is an approved value | Validity | stg_transactions.payment_format | `payment_format not in ('ACH','Wire','Cheque','Credit Card','Cash','Reinvestment','Bitcoin')` | 100% | Critical | Payments Operations | Profiling | `accepted_values_stg_transactions_payment_format` | Automated |
| DQ-07 | Account key (bank + account) is unique | Uniqueness | stg_accounts.bank_id, account_number | `count(*) > count(distinct bank_id \|\| '-' \|\| account_number)` | 100% | Critical | Data Governance Officer | PF-10 | `unique_stg_accounts_bank_id_account_number` | Automated |
| DQ-08 | Account number is populated | Completeness | stg_accounts.account_number | `account_number is null` | 100% | Critical | Data Governance Officer | PF-09 | `not_null_stg_accounts_account_number` | Automated |
| DQ-09 | Sender exists in account master | Referential integrity | stg_transactions to stg_accounts | Left join on bank_id + account_number returns no match | 100% | Critical | Data Governance Officer | PF-09, PF-10 | `assert_all_senders_in_account_master` | Automated |
| DQ-10 | Receiver exists in account master | Referential integrity | stg_transactions to stg_accounts | Left join on to_bank_id + to_account returns no match | 100% | Critical | Data Governance Officer | PF-09 | Planned: `assert_all_receivers_in_account_master` (PDQ-12) | Planned |
| DQ-11 | Every payment has a USD amount paid | Completeness | fct_payments.amount_paid_usd | `amount_paid_usd is null` (currency missing from fx_rates) | 100% | Critical | Finance Reporting Lead | PF-08 | `not_null_fct_payments_amount_paid_usd` | Automated |
| DQ-12 | Every payment has a USD amount received | Completeness | fct_payments.amount_received_usd | `amount_received_usd is null` | 100% | Critical | Finance Reporting Lead | PF-08 | `not_null_fct_payments_amount_received_usd` | Automated |
| DQ-13 | FX reference has one rate per currency | Uniqueness, Completeness | fx_rates.currency | Duplicate or null currency | 100% | Critical | Finance Reporting Lead | PF-12 | `unique_fx_rates_currency`, `not_null_fx_rates_currency` | Automated |
| DQ-14 | FX rate is populated | Completeness | fx_rates.usd_per_unit | `usd_per_unit is null` | 100% | Critical | Finance Reporting Lead | PF-12 | `not_null_fx_rates_usd_per_unit` | Automated |
| DQ-15 | Cross-currency payments reconcile in USD | Accuracy / reconciliation | fct_payments | `payment_currency <> receiving_currency and abs(amount_paid_usd - amount_received_usd) > greatest(0.01 * amount_paid_usd, 0.05)` | 100% | Critical | Finance Reporting Lead | PF-12 | `assert_cross_currency_payments_reconcile` | Automated |
| DQ-16 | Payment format and currency agree on Bitcoin | Consistency | stg_transactions.payment_format, payment_currency | `(payment_format = 'Bitcoin') <> (payment_currency = 'Bitcoin')` | 131 known source rows flagged; 0 new | Warning | Payments Operations | PF-04 | Planned: `assert_format_currency_consistent` (PDQ-13) | Planned |
| DQ-17 | Payment amounts are positive | Validity | stg_transactions.amount_paid, amount_received | `amount_paid <= 0 or amount_received <= 0` | 100% | Critical | Finance Reporting Lead | Profiling (min 0.000001) | Planned: `assert_amounts_positive` (PDQ-12) | Planned |
| DQ-18 | Payment amount is within a believable range | Reasonableness | fct_payments.amount_paid_usd | `amount_paid_usd >` threshold (to be set from distribution) | Flag all; review | Warning | Payments Operations | PF-05 | Planned: `assert_amount_within_threshold` (PDQ-14) | Planned |
| DQ-19 | No transactions dated in the future | Validity | stg_transactions.transaction_ts | `transaction_ts > current_timestamp` | 100% | Critical | Data Engineering Lead | Profiling (max 2022-09-18) | Planned: `assert_no_future_transactions` (PDQ-12) | Planned |
| DQ-20 | Daily volume is complete for the reporting window | Timeliness | fct_payments by transaction_date | Any day in window with volume below 25% of the window's daily median | 100% of days in window | Warning | Finance Reporting Lead | PF-06 | Planned: `assert_daily_volume_complete` (PDQ-12) | Planned |

## 5. Coverage summary

**By status:** 15 automated, 5 planned (20 total)

| Dimension | Rules | Automated |
|---|---|---|
| Completeness | DQ-02, DQ-05, DQ-08, DQ-11, DQ-12, DQ-13, DQ-14 | 7 of 7 |
| Uniqueness | DQ-01, DQ-07, DQ-13 | 3 of 3 |
| Validity | DQ-03, DQ-04, DQ-06, DQ-17, DQ-19 | 3 of 5 |
| Referential integrity | DQ-09, DQ-10 | 1 of 2 |
| Accuracy / reconciliation | DQ-15 | 1 of 1 |
| Consistency | DQ-16 | 0 of 1 |
| Reasonableness | DQ-18 | 0 of 1 |
| Timeliness | DQ-20 | 0 of 1 |

*DQ-13 covers both uniqueness and completeness.*

**By finding:** every profiling finding that needs a rule has one. PF-02 (DQ-03, DQ-04), PF-04 (DQ-16), PF-05 (DQ-18), PF-06 (DQ-20), PF-08 (DQ-11, DQ-12), PF-09 (DQ-05, DQ-08, DQ-09, DQ-10), PF-10 (DQ-07, DQ-09), PF-12 (DQ-13, DQ-14, DQ-15). PF-01, PF-03, PF-07 and PF-11 are resolved by design in staging and do not need a recurring rule.

## 6. Change log
| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-12-06 | Initial catalog: 20 rules, 15 automated |