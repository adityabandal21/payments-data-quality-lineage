-- Staging model for payment transactions.
-- Purpose: rename columns, fix data types, standardize bank codes.
-- Resolves profiling findings PF-01 (ambiguous names), PF-02 (bank codes), PF-03 (money types).

{{ config(materialized='table') }}

with source as (

    select * from {{ source('raw', 'raw_transactions') }}

),

renamed as (

    select
        -- surrogate key: the source has no transaction ID, so we create one
        row_number() over (
            order by "Timestamp", "From Bank", "Account", "To Bank", "Account_1", "Amount Paid"
        )                                               as transaction_id,

        "Timestamp"                                     as transaction_ts,
        cast("Timestamp" as date)                       as transaction_date,

        -- PF-02: bank codes arrive as text with leading zeros ('010'); store as integer to match the account master
        try_cast("From Bank" as integer)                as from_bank_id,
        "Account"                                       as from_account,        -- PF-01: was "Account"
        try_cast("To Bank" as integer)                  as to_bank_id,
        "Account_1"                                     as to_account,          -- PF-01: was "Account_1"

        -- PF-03: money as exact decimals; 8 decimal places so Bitcoin amounts are not rounded to zero
        cast("Amount Paid" as decimal(22, 8))           as amount_paid,
        "Payment Currency"                              as payment_currency,
        cast("Amount Received" as decimal(22, 8))       as amount_received,
        "Receiving Currency"                            as receiving_currency,

        "Payment Format"                                as payment_format,
        cast("Is Laundering" as boolean)                as is_laundering

    from source

)

select * from renamed