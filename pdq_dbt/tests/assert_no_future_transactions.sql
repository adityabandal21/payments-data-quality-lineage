-- DQ-19 Validity: no transaction can be dated after the moment the data is processed.
-- Future timestamps usually mean a clock, time zone or parsing error. Passes when ZERO rows are returned.

select transaction_id, transaction_ts
from {{ ref('stg_transactions') }}
where transaction_ts > cast(current_timestamp as timestamp)