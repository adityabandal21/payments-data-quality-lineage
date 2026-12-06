-- Staging model for the account master.
-- Purpose: rename columns to snake_case and align bank ID type with transactions (PF-02).

with source as (

    select * from {{ source('raw', 'raw_accounts') }}

),

renamed as (

    select
        cast("Bank ID" as integer)      as bank_id,
        "Bank Name"                     as bank_name,
        "Account Number"                as account_number,
        "Entity ID"                     as entity_id,
        "Entity Name"                   as entity_name

    from source

)

select * from renamed