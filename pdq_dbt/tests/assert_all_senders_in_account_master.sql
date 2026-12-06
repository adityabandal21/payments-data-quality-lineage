-- Referential integrity: every transaction's sender (bank + account) must exist in the account master.
-- A dbt test passes when this query returns ZERO rows.

select t.transaction_id, t.from_bank_id, t.from_account
from {{ ref('stg_transactions') }} t
left join {{ ref('stg_accounts') }} a
    on t.from_bank_id = a.bank_id
   and t.from_account = a.account_number
where a.account_number is null