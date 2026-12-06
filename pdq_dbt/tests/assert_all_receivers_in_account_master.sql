-- DQ-10 Referential integrity: every receiving account (bank + account) must exist in the account master.
-- Passes when ZERO rows are returned.

select t.transaction_id, t.to_bank_id, t.to_account
from {{ ref('stg_transactions') }} t
left join {{ ref('stg_accounts') }} a
    on t.to_bank_id = a.bank_id
   and t.to_account = a.account_number
where a.account_number is null