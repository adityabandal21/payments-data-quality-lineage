-- Reporting fact table: one row per payment, with USD amounts and DQ flags.
-- Resolves PF-08 (mixed currencies) and PF-06 (incomplete days after Sept 10).
-- Flags PF-04 (format/currency mismatch) and PF-05 (unusually large payments) for Payments Operations.
-- Working assumption (open question Q1): amount_paid is the official reporting amount.

{{ config(materialized='table') }}

with transactions as (

    select * from {{ ref('stg_transactions') }}

),

fx as (

    select * from {{ ref('fx_rates') }}

),

final as (

    select
        t.transaction_id,
        t.transaction_ts,
        t.transaction_date,
        t.from_bank_id,
        t.from_account,
        t.to_bank_id,
        t.to_account,
        t.payment_format,

        t.amount_paid,
        t.payment_currency,
        cast(round(t.amount_paid * fx_paid.usd_per_unit, 2) as decimal(22, 2))          as amount_paid_usd,

        t.amount_received,
        t.receiving_currency,
        cast(round(t.amount_received * fx_recv.usd_per_unit, 2) as decimal(22, 2))      as amount_received_usd,

        -- PF-06: flag the usable reporting window
        t.transaction_date between date '2022-09-01' and date '2022-09-10'              as is_in_reporting_window,

        -- DQ-16 / PF-04: payment format and currency must agree on Bitcoin (flag only; known source issue)
        (t.payment_format = 'Bitcoin') <> (t.payment_currency = 'Bitcoin')              as is_format_currency_mismatch,

        -- DQ-18 / PF-05: flag unusually large payments for review (threshold set in dbt_project.yml vars)
        cast(round(t.amount_paid * fx_paid.usd_per_unit, 2) as decimal(22, 2))
            > {{ var('large_payment_threshold_usd') }}                                  as is_unusually_large,

                t.is_laundering,

        -- PF-07: synthetic RTP payments are labeled so reports can include or exclude them
        t.is_synthetic

    from transactions t
    left join fx as fx_paid
        on t.payment_currency = fx_paid.currency
    left join fx as fx_recv
        on t.receiving_currency = fx_recv.currency

)

select * from final