-- Reconciliation: for cross-currency payments, USD value paid must match USD value received
-- within the greater of 1% or $0.05 (tolerance covers cent rounding on sub-dollar payments). See PF-12.
-- Passes when ZERO rows are returned.

select
    transaction_id,
    payment_currency,
    receiving_currency,
    amount_paid_usd,
    amount_received_usd
from {{ ref('fct_payments') }}
where payment_currency <> receiving_currency
  and abs(amount_paid_usd - amount_received_usd) > greatest(0.01 * amount_paid_usd, 0.05)