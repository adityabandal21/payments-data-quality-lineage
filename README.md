# Payments Data Quality and Lineage

Data quality, mapping and lineage for 5 million payment transactions, built the way a bank BA and data team would: profiling, requirements, a tested dbt pipeline, a data quality rule catalog and full documentation.

> Personal portfolio project using public synthetic data for a fictional bank (Northbridge Bank).

## The business problem
Northbridge Bank is modernizing payments across ACH, Wire, Cheque, Card and instant rails. Finance and Operations found that payment reports did not reconcile to the source. As the BA, I profiled the data, defined requirements and data quality rules, and delivered a tested pipeline with documented lineage so every reported number can be traced back to the source file.

## Architecture
![Data lineage](diagrams/data_lineage.png)

| Layer | Objects | Purpose |
|---|---|---|
| Source | IBM AML synthetic CSVs (Kaggle) | 5,078,345 transactions, 518,581 accounts |
| Raw | `raw_transactions`, `raw_accounts` | Loaded as-is in DuckDB |
| Staging | `stg_transactions`, `stg_accounts` | Rename, exact decimal types, standardized bank codes, surrogate key |
| Reference | `fx_rates`, `dq_rule_map` | dbt seeds under version control |
| Marts | `fct_payments`, `dq_run_summary` | USD amounts, reporting window, DQ flags, DQ results per run |
| Controls | 23 dbt tests, `dq_results` | 20 catalog rules enforced and logged on every build |

## Key findings
| # | Finding | Impact | Resolution |
|---|---|---|---|
| PF-10 | 8 account numbers exist at two banks | A join on account number alone **double-counted 50 transactions** | Composite key (bank + account) and a uniqueness test |
| PF-12 | Source FX rates match 2020 to 2021 levels, not 2022 | Market rates caused **USD breaks of up to 32%** | Rates derived from 72,170 source payments: **100% reconcile** |
| PF-04 | Payment format and currency contradict on Bitcoin | 131 misclassified payments (totals hid it: they showed only 25) | Flagged for Operations; test errors if the count grows |
| PF-05 | Extreme amounts (max $26.6B) | 138 payments over $1B, including **12 cash payments over $1B** | Configurable review threshold above the 99.99th percentile |
| PF-11 | Requirement said DECIMAL(18,2) | Bitcoin amounts would round to 0.00 | Changed to DECIMAL(22,8), recorded as a requirement change |

Full list: [profiling notes](docs/profiling_notes.md) (PF-01 to PF-12).

## Data quality framework
- **20 rules** across 8 dimensions (completeness, uniqueness, validity, consistency, referential integrity, reconciliation, reasonableness, timeliness): [DQ rule catalog](docs/dq_rule_catalog.md)
- **100% automated** as 23 dbt tests, with Critical (block) and Warning (flag) severities
- **Results logged on every run** to `dq_results` via dbt hooks, with pass % per rule, ready for the dashboard

## Documents
| Document | Purpose |
|---|---|
| [Project charter](docs/01_charter.md) | Problem, scope, stakeholders, success metrics |
| [Profiling notes](docs/profiling_notes.md) | Column profile, 12 findings, limitations, open questions |
| [DQ rule catalog](docs/dq_rule_catalog.md) | 20 rules with logic, thresholds, owners and enforcing tests |
| [Data lineage](docs/data_lineage.md) | Business, technical and column-level lineage |
| [Mapping and data dictionary](docs/source_to_target_mapping.xlsx) | 58 columns: source, transformation, type, owner, definition, allowed values |

## Tools
DuckDB · dbt Core · SQL · Python · Jira (Scrum) · draw.io · Git/GitHub · Tableau Public (Sprint 2)

## How to run
```bash
# 1. Python environment
python3.12 -m venv .venv && source .venv/bin/activate
pip install dbt-core dbt-duckdb kaggle

# 2. Download data (requires a Kaggle API token)
kaggle datasets download ealtman2019/ibm-transactions-for-anti-money-laundering-aml -f HI-Small_Trans.csv -p data/raw --unzip
kaggle datasets download ealtman2019/ibm-transactions-for-anti-money-laundering-aml -f HI-Small_accounts.csv -p data/raw --unzip

# 3. Load the raw layer
duckdb data/payments.duckdb < sql/00_load_raw.sql

# 4. Build models, seeds and tests (results are logged to dq_results)
cd pdq_dbt
dbt build
dbt docs generate && dbt docs serve
```

## Agile delivery
Run as Scrum in Jira: 2 epics, 12 user stories with Given/When/Then acceptance criteria. **Sprint 1: 36 of 36 points delivered.** Evidence for each story (row counts, test results) is recorded on the ticket. See [`agile/`](agile/) for the burndown and retrospective.

## Next (Sprint 2)
Tableau Public dashboard (payment volumes and DQ scores), synthetic instant-payment records (PF-07), test plan and UAT, requirements traceability matrix.

## Author
**Aditya Bandal**, Business Analyst · [LinkedIn](https://www.linkedin.com/in/adityabandal) · [Portfolio](https://adityabandal21.github.io/)