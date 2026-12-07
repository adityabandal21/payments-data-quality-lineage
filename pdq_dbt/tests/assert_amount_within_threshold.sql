-- DQ-18 Reasonableness: payments above the review threshold are flagged for Payments Operations.
-- Threshold: dbt var large_payment_threshold_usd (USD 1 billion, above p99.99). Severity WARN: review, not block.

{{ config(severity='warn') }}

select
    transaction_id,
    transaction_date,
    payment_format,
    amount_paid,
    payment_currency,
    amount_paid_usd
from {{ ref('fct_payments') }}
where is_unusually_large
  and is_in_reporting_window