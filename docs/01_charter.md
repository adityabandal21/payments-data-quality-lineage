# Project Charter: Payments Data Quality and Lineage

**Organization:** Northbridge Bank (fictional)
**Prepared by:** Aditya Bandal, Business Analyst
**Date:** December 5, 2026
**Version:** 1.0
**Status:** Approved

> Personal portfolio project using public synthetic data for a fictional bank.

## 1. Background
Northbridge Bank is modernizing its payments platform across ACH, Wire, Cheque, Card and instant payment rails. As payment data moves from the payments hub into the reporting warehouse, Finance and Operations have reported that transaction counts and totals do not always match the source. Initial profiling confirmed the problem is real: joining transactions to the account master on account number alone silently duplicated 50 transactions, because 8 account numbers exist at two different banks.

## 2. Problem statement
Finance and Operations cannot fully trust payment reports because data is mapped, joined and validated inconsistently between source and reporting layers, which leads to reconciliation breaks, manual rework and risk of inaccurate regulatory and management reporting.

## 3. Objectives
1. Document a complete source-to-target mapping and data lineage for payment transactions and account master data by the end of Sprint 1.
2. Define and automate at least 15 data quality rules covering completeness, validity, consistency, uniqueness, timeliness and referential integrity by the end of Sprint 2.
3. Deliver a data quality dashboard that shows DQ scores by payment rail and rule, so issues are detected before reports are published.

## 4. Scope
**In scope**
- Transaction data and account master data (IBM AML synthetic dataset, HI-Small)
- Reporting window of September 1 to 10, 2022 (usable data period identified in profiling)
- Payment rails: ACH, Wire, Cheque, Credit Card, Cash, Reinvestment, Bitcoin, plus synthetic instant payment (RTP) records
- Data profiling, data mapping, data dictionary, lineage, DQ rules, DQ results logging and DQ dashboard
- Test cases, UAT and requirements traceability

**Out of scope**
- Fraud and AML detection logic (covered in a separate project)
- Real-time or streaming processing
- Fixing defects in upstream source systems (defects are logged and reported only)
- Live FX rate feeds (a static reference rate table will be used)

## 5. Stakeholders
| Role | Interest | Involvement |
|---|---|---|
| Head of Payments Operations (Sponsor) | Reliable payment data across all rails | Approves scope, priorities and final sign-off |
| Finance Reporting Lead | Daily totals that reconcile to source | Defines reporting requirements, performs UAT |
| Data Governance Officer | Documented ownership, lineage and controls | Reviews data dictionary, DQ rules and controls register |
| Data Engineering Lead | Clear, buildable requirements | Reviews mapping and model design |
| QA Lead | Testable acceptance criteria | Reviews test plan and test cases |
| Business Analyst | Requirements, mapping, DQ rules, UAT coordination | Owns deliverables and backlog |

## 6. Deliverables
1. Data profiling notes (complete, findings PF-01 to PF-10)
2. Source-to-target mapping and data dictionary
3. DQ rule catalog (rule ID, dimension, logic, threshold, owner)
4. dbt models (raw, staging, mart) with automated DQ tests
5. DQ results log table
6. Data lineage diagram (dbt lineage graph and draw.io diagram)
7. DQ and payments dashboard in Tableau Public
8. Test plan, test cases, defect log and UAT sign-off
9. Requirements Traceability Matrix (RTM)
10. Agile artifacts: Jira backlog, sprint board, burndown and retrospective notes

## 7. Success metrics
| Metric | Target |
|---|---|
| Critical DQ rules pass rate on reporting data | At least 98% |
| Transactions duplicated by account joins | Zero |
| Daily transaction count variance, source vs report | Zero |
| Requirements traced to passed test cases | 100% |
| Profiling findings with a documented resolution | 10 of 10 |

## 8. Assumptions and constraints
**Assumptions**
- The synthetic dataset is representative enough to demonstrate real payment data issues.
- A static FX reference table is acceptable for converting amounts to USD.
- Stakeholder decisions on open questions (official amount field, outlier threshold) are documented by the BA as working assumptions.

**Constraints**
- Free tools only (DuckDB, dbt Core, Tableau Public, Jira free plan, draw.io).
- Usable data is limited to 10 days (September 1 to 10, 2022).
- One BA working about 10 hours per week.

## 9. Risks
| Risk | Impact | Mitigation |
|---|---|---|
| Source data incomplete after September 10 | Misleading daily trends | Limit reporting window to September 1 to 10; flag tail data |
| No live FX rates for USD conversion | Inaccurate cross-currency totals | Use a documented static reference rate table; state as a limitation |
| Duplicate account numbers across banks | Inflated totals in joined reports | Composite key (bank ID plus account number); uniqueness DQ rule |
| Bank code formats differ between tables | Failed or missing joins | Standardize bank codes in staging before joining |
| Source contains no instant payment rails | Scope gap against modernization goals | Generate clearly labeled synthetic RTP records |

## 10. Timeline
| Sprint | Dates | Focus |
|---|---|---|
| Sprint 1 | December 7 to 20, 2026 | Profiling sign-off, mapping, data dictionary, staging and mart models, DQ rules |
| Sprint 2 | December 21, 2026 to January 3, 2027 | DQ results log, dashboard, testing, UAT, RTM, documentation |

## 11. Approval
| Name | Role | Decision | Date |
|---|---|---|---|
| [Fictional sponsor name] | Head of Payments Operations | Approved | December 5, 2026 |
| Aditya Bandal | Business Analyst | Prepared | December 5, 2026 |