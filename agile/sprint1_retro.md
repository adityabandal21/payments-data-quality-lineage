# Sprint 1 Retrospective

**Sprint:** PDQ Sprint 1 | **Goal:** Map the payment data and automate core data quality rules | **Result:** 36 of 36 points, 12 of 12 stories

## What went well
- **Profiling before building** paid off: 12 findings shaped the requirements, and two of them (PF-10 duplicate joins, PF-12 FX era mismatch) would have silently broken reconciliation.
- **Testing against the data, not assumptions:** row-level checks showed 131 bad rows where totals suggested 25; a sub-cent amount hypothesis was disproved and recorded.
- **Every rule automated:** all 20 catalog rules run as dbt tests, with results logged per run.
- **Evidence on every ticket:** each story closed with row counts or test results, not just "done".

## What didn't go well
- **Working directory mistakes:** several commands ran from the wrong folder (project root vs `pdq_dbt`), creating files in the wrong place.
- **YAML indentation:** hooks were nested under `vars:` by accident; dbt would have silently ignored them.
- **Copy and paste errors:** multi-line pastes merged lines in the DuckDB CLI and lost lines in VS Code.
- **First FX approach was wrong:** market rates did not match the source era; caught by a validation check, but cost a rework.

## What to change in Sprint 2
- Check the prompt (`pdq_dbt %` vs project root) before every `dbt` or `git` command.
- Validate reference data against the source **before** building on it.
- Paste one statement at a time into CLIs; review whole files after editing YAML.
- Keep updating Jira as work finishes, not in batches at the end.

## Carry-over and open questions
- Q1 (official amount: paid vs received) and Q3 (data-implied FX rates acceptable?) need stakeholder confirmation.
- PF-07: instant payment rails missing; synthetic records planned for Sprint 2.