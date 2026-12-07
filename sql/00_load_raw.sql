-- Load the raw IBM AML synthetic files into DuckDB, unchanged (raw layer).
-- Run from the project root:  duckdb data/payments.duckdb < sql/00_load_raw.sql

create or replace table raw_transactions as
select * from read_csv_auto('data/raw/HI-Small_Trans.csv');

create or replace table raw_accounts as
select * from read_csv_auto('data/raw/HI-Small_accounts.csv');

select 'raw_transactions' as table_name, count(*) as row_count from raw_transactions
union all
select 'raw_accounts', count(*) from raw_accounts;