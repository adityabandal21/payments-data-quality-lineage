-- DQ-20 Timeliness: every day in the reporting window must exist and have at least 25% of the
-- window's median daily volume. Catches missing or partially loaded days (see PF-06).
-- Severity WARN: logged for review, does not stop the build.

{{ config(severity='warn') }}

with expected_days as (

    select cast(d as date) as transaction_date
    from range(date '2022-09-01', date '2022-09-11', interval 1 day) as t(d)

),

daily as (

    select transaction_date, count(*) as txns
    from {{ ref('fct_payments') }}
    where is_in_reporting_window
    group by 1

),

median_volume as (

    select median(txns) as median_txns from daily

)

select
    e.transaction_date,
    coalesce(d.txns, 0)     as txns,
    m.median_txns
from expected_days e
left join daily d on e.transaction_date = d.transaction_date
cross join median_volume m
where coalesce(d.txns, 0) < 0.25 * m.median_txns