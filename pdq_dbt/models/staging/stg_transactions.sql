-- Staging model for payment transactions.
-- Purpose: rename columns, fix data types, standardize bank codes, add surrogate key.
-- Combines source data with clearly labeled SYNTHETIC RTP payments (PF-07, PDQ-17).
-- Resolves PF-01 (ambiguous names), PF-02 (bank codes), PF-03 / PF-11 (money types).

{{ config(materialized='table') }}

with source_rows as (

    select
        row_number() over (
            order by "Timestamp", "From Bank", "Account", "To Bank", "Account_1", "Amount Paid"
        )                                   as transaction_id,
        *,
        false                               as is_synthetic
    from {{ source('raw', 'raw_transactions') }}

),

synthetic_rows as (

    -- synthetic IDs start at 100,000,001 so real transaction IDs never change
    select
        100000000 + row_number() over (
            order by "Timestamp", "Account", "Account_1", "Amount Paid"
        )                                   as transaction_id,
        *,
        true                                as is_synthetic
    from {{ source('raw', 'raw_rtp_synthetic') }}

),

combined as (

    select * from source_rows
    union all by name
    select * from synthetic_rows

),

renamed as (

    select
        transaction_id,
        "Timestamp"                                     as transaction_ts,
        cast("Timestamp" as date)                       as transaction_date,

        try_cast("From Bank" as integer)                as from_bank_id,       -- PF-02
        "Account"                                       as from_account,       -- PF-01
        try_cast("To Bank" as integer)                  as to_bank_id,         -- PF-02
        "Account_1"                                     as to_account,         -- PF-01

        cast("Amount Paid" as decimal(22, 8))           as amount_paid,        -- PF-03 / PF-11
        "Payment Currency"                              as payment_currency,
        cast("Amount Received" as decimal(22, 8))       as amount_received,
        "Receiving Currency"                            as receiving_currency,

        "Payment Format"                                as payment_format,
        cast("Is Laundering" as boolean)                as is_laundering,
        is_synthetic                                                           -- PF-07

    from combined

)

select * from renamed