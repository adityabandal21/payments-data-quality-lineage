-- DQ-16 Consistency: payment format and payment currency must agree on Bitcoin.
-- 131 rows are a KNOWN source issue (PF-04): flagged for Payments Operations, not fixed.
-- WARN while the count is 1 to 131; ERROR if it ever exceeds 131 (meaning NEW bad data arrived).

{{ config(severity='error', warn_if='>0', error_if='>131') }}

select
    transaction_id,
    payment_format,
    payment_currency,
    amount_paid,
    transaction_date
from {{ ref('fct_payments') }}
where is_format_currency_mismatch