"""
PDQ-17 / PF-07: generate synthetic RTP (instant payment) transactions.

- Senders and receivers are sampled from the real account master (raw_accounts),
  so referential integrity rules DQ-09 and DQ-10 still apply.
- Same columns as raw_transactions; loaded into a separate table (raw_rtp_synthetic)
  and labeled is_synthetic downstream, so synthetic data never mixes silently with source data.
- Fixed seed: every run produces the same rows (reproducible).

Run from the project root:  python scripts/generate_rtp.py
"""
from pathlib import Path

import duckdb
import numpy as np
import pandas as pd

SEED = 42
N_PAYMENTS = 5_000
MEDIAN_USD = 500          # typical RTP payment size (design assumption)
MAX_USD = 1_000_000       # per-payment cap (design assumption)
WINDOW_START = "2022-09-01"
WINDOW_END = "2022-09-10"
DB_PATH = "data/payments.duckdb"
CSV_PATH = Path("data/synthetic/rtp_transactions.csv")

rng = np.random.default_rng(SEED)
con = duckdb.connect(DB_PATH)

# 1. Sample a pool of real accounts (bank + account number) from the account master
accounts = con.execute("""
    select "Bank ID" as bank_id, "Account Number" as account_number
    from raw_accounts
    using sample reservoir(20000 rows) repeatable (42)
""").df()

# 2. Pick a sender and a receiver for each payment; make sure they differ
s_idx = rng.integers(0, len(accounts), N_PAYMENTS)
r_idx = rng.integers(0, len(accounts), N_PAYMENTS)
same = s_idx == r_idx
while same.any():
    r_idx[same] = rng.integers(0, len(accounts), same.sum())
    same = s_idx == r_idx
senders = accounts.iloc[s_idx].reset_index(drop=True)
receivers = accounts.iloc[r_idx].reset_index(drop=True)

# 3. Timestamps: RTP runs 24/7, but weekends are lighter (weight 0.4 vs 1.0)
days = pd.date_range(WINDOW_START, WINDOW_END, freq="D")
weights = np.where(days.dayofweek >= 5, 0.4, 1.0)
weights = weights / weights.sum()
chosen_days = rng.choice(days, size=N_PAYMENTS, p=weights)
seconds = rng.integers(0, 24 * 60 * 60, N_PAYMENTS)
timestamps = pd.to_datetime(chosen_days) + pd.to_timedelta(seconds, unit="s")

# 4. Amounts: log-normal around the median, capped at the per-payment limit
amounts = rng.lognormal(mean=np.log(MEDIAN_USD), sigma=1.3, size=N_PAYMENTS)
amounts = np.clip(amounts, 1.00, MAX_USD).round(2)

# 5. Build rows in the same shape as raw_transactions (bank codes as zero-padded text, like the source)
df = pd.DataFrame({
    "Timestamp": timestamps.floor("min"),
    "From Bank": [f"{b:03d}" for b in senders["bank_id"]],
    "Account": senders["account_number"],
    "To Bank": [f"{b:03d}" for b in receivers["bank_id"]],
    "Account_1": receivers["account_number"],
    "Amount Received": amounts,
    "Receiving Currency": "US Dollar",
    "Amount Paid": amounts,
    "Payment Currency": "US Dollar",
    "Payment Format": "RTP",
    "Is Laundering": 0,
}).sort_values("Timestamp").reset_index(drop=True)

# 6. Load into DuckDB (separate raw table) and save a CSV copy for transparency
con.register("rtp_df", df)
con.execute("create or replace table raw_rtp_synthetic as select * from rtp_df")
CSV_PATH.parent.mkdir(parents=True, exist_ok=True)
df.to_csv(CSV_PATH, index=False)

summary = con.execute("""
    select count(*) as payments,
           min("Timestamp") as first_ts,
           max("Timestamp") as last_ts,
           round(median("Amount Paid"), 2) as median_usd,
           round(max("Amount Paid"), 2) as max_usd
    from raw_rtp_synthetic
""").df()
print(summary.to_string(index=False))
con.close()