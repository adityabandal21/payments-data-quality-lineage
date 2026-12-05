# Data Profiling Notes: Payments Data Quality and Lineage

**Author:** Aditya Bandal
**Date:** December 5, 2026
**Status:** Draft v1

## 1. Dataset overview
- **Source:** IBM Transactions for Anti Money Laundering (Kaggle, synthetic), HI-Small files
- **Tables profiled:** raw_transactions (5,078,345 rows, 11 columns), raw_accounts (518,581 rows, 5 columns)
- **Date range:** 2022-09-01 to 2022-09-18
- **Tool:** DuckDB

[Write 2 to 3 sentences: why profiling was done before building anything, and what the reader will find in this document.]

## 2. Column profile

### raw_transactions
| Column | Type | Null % | Notes |
|---|---|---|---|
| Timestamp | timestamp | 0% | [range, daily pattern] |
| From Bank | varchar | 0% | [leading zeros] |
| Account | varchar | 0% | [sender account, ambiguous name] |
| To Bank | varchar | 0% | |
| Account_1 | varchar | 0% | [receiver account, renamed by DuckDB] |
| Amount Received | double | 0% | |
| Receiving Currency | varchar | 0% | |
| Amount Paid | double | 0% | [min, max, median] |
| Payment Currency | varchar | 0% | [15 currencies] |
| Payment Format | varchar | 0% | [7 formats with %] |
| Is Laundering | bigint | 0% | [0/1 flag, used in Project 2] |

### raw_accounts
| Column | Type | Null % | Notes |
|---|---|---|---|
| Bank Name | varchar | 0% | |
| Bank ID | bigint | 0% | [stored as number, loses leading zeros] |
| Account Number | varchar | 0% | [8 numbers not unique] |
| Entity ID | varchar | 0% | |
| Entity Name | varchar | 0% | [synthetic placeholder names] |

## 3. Findings
| ID | Finding | Type | Status |
|---|---|---|---|
| PF-01 | Duplicate column name Account / Account_1 | Structure | Rename in staging |
| PF-02 | Bank code is text with leading zeros in transactions, a number in accounts | Mapping | Standardize in staging |
| PF-03 | Amounts stored as floating-point numbers | Data type | Convert to DECIMAL(18,2) |
| PF-04 | 131 rows where Payment Format and Payment Currency contradict each other on Bitcoin | Consistency | DQ rule |
| PF-05 | Maximum Amount Paid is about 1.05 trillion | Reasonableness | Outlier rule, investigate |
| PF-06 | Sept 11 to 18 contain only 1,108 rows | Completeness | Report on Sept 1 to 10 only |
| PF-07 | No RTP, Zelle or FedNow payments in the source | Scope gap | Generate synthetic rows |
| PF-08 | 15 currencies mixed in amount columns | Requirement | USD conversion needed |
| PF-09 | Zero nulls, zero orphan senders and receivers, zero sub-cent fiat amounts | Checks passed | Keep as preventive rules |
| PF-10 | 8 account numbers exist at two banks; naive join duplicates 50 transactions (about 40,134 in mixed currencies) | Uniqueness / key design | Key = bank ID + account number |

[Below the table, write one short paragraph each for PF-04, PF-06 and PF-10: what you found, how you found it, and why it matters to the business. These three are your strongest findings.]

## 4. Data limitations
[List 3 to 4 bullets: synthetic data, placeholder entity names, effectively 10 days of usable data, missing payment rails.]

## 5. Open questions for stakeholders
[List 3 to 5 questions in plain business language. For example: Which amount is the official reporting amount, Paid or Received? Which FX rate source and date should be used for USD conversion? What is the threshold for an unusually large payment?]