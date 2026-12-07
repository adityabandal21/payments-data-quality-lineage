-- PDQ-15: DQ results per run, joined to the rule catalog, with pass %.
-- A view, so it always reflects every run logged so far. Feeds the DQ dashboard (Sprint 2).

{{ config(materialized='view') }}

with results as (

    select * from {{ source('dq', 'dq_results') }}

),

rules as (

    select * from {{ ref('dq_rule_map') }}

)

select
    r.run_id,
    r.run_ts,
    m.rule_id,
    m.dimension,
    m.severity,
    r.test_name,
    r.model_tested,
    r.status,
    r.rows_checked,
    r.rows_failed,
    round(100.0 * (r.rows_checked - coalesce(r.rows_failed, 0)) / nullif(r.rows_checked, 0), 4)  as pass_pct,
    r.execution_seconds
from results r
left join rules m
    on r.test_name = m.test_name