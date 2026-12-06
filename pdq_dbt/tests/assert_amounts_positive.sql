-- DQ-17 Validity: payment amounts must be greater than zero.
-- A zero or negative amount is not a valid payment. Passes when ZERO rows are returned.

select transaction_id, amount_paid, amount_received
from {{ ref('stg_transactions') }}
where amount_paid <= 0
   or amount_received <= 0