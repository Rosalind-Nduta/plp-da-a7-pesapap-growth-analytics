# PesaPap Growth Analytics

## Project summary
PesaPap is a Kenyan digital-payments start-up (synthetic data, seed 77). This project validates the data, answers business questions in SQL, builds a KPI scorecard, segments customers (RFM), measures cohort retention and analyses an onboarding A/B test.

## Headline recommendation
**Roll out the simplified sign-up screen (group B), with monitoring.** Conversion rose from 10.46% to 13.81% (+3.34 points, 95% CI 1.01 to 5.67; p = 0.0061).

## Tables
| Table | Description | Primary key | Foreign key |
|---|---|---|---|
| `users` | One row per user: signup date, county, acquisition channel | `user_id` | none |
| `transactions` | One row per transaction: date, product, amount (KES) | `txn_id` | `user_id` → `users.user_id` |
| `experiment` | One row per user: test group and whether they converted | `user_id` | `user_id` → `users.user_id` |

`clean_transactions` is a view that keeps transactions dated on or after the user's signup date.

## Data quality
3,737 of 12,000 transactions (31.14%, KES 5,022,531) are dated before signup, affecting 1,749 users. They are impossible as recorded, so they are excluded from analysis but kept in the raw table.

## How to run
1. `pip install -r requirements.txt` (Google Colab already has these).
2. Open `pesapap_analysis.ipynb` from the repository root and choose *Restart and run all*.
3. The notebook runs `generate_data.py`, builds `pesapap.db` and runs `sql/queries.sql`.

In Colab, first upload `generate_data.py` and `sql/queries.sql` to the Files panel.

## Files
- `generate_data.py`: data generator
- `sql/queries.sql`: SQL queries
- `pesapap_analysis.ipynb`: full analysis
- `reports/growth_memo.md`: recommendation memo

## Note on SQL questions
The official wording of questions a to h was not available to me. The questions in `sql/queries.sql` were defined from the project scenario, and each is stated above its query.
