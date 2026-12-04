-- PesaPap SQL queries (SQLite). "clean_transactions" = transactions dated on or after signup.
-- The list of questions a to h was not available, so they were defined from the project scenario.

-- name: validation
-- Business question: How many transactions are dated before the user signed up, and what are they worth?
SELECT
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)        AS invalid_txns,
    COUNT(*)                                                           AS total_txns,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END)
          / COUNT(*), 2)                                               AS invalid_txn_pct,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END) AS invalid_value_kes,
    COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date THEN t.user_id END) AS affected_users
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id;

-- name: a
-- Business question: What are total transaction value, count, active users and average value?
SELECT
    COUNT(*)                 AS transactions,
    SUM(amount)              AS total_value_kes,
    COUNT(DISTINCT user_id)  AS active_users,
    ROUND(AVG(amount), 2)    AS avg_txn_value_kes
FROM clean_transactions;

-- name: b
-- Business question: Which products drive transaction value?
SELECT
    product,
    COUNT(*)    AS transactions,
    SUM(amount) AS total_value_kes,
    ROUND(100.0 * SUM(amount) / SUM(SUM(amount)) OVER (), 2) AS value_share_pct
FROM clean_transactions
GROUP BY product
ORDER BY total_value_kes DESC;

-- name: c
-- Business question: How do counties rank by transaction value?
SELECT
    u.county,
    COUNT(DISTINCT t.user_id) AS active_users,
    SUM(t.amount)             AS total_value_kes,
    RANK() OVER (ORDER BY SUM(t.amount) DESC) AS value_rank
FROM clean_transactions AS t
JOIN users AS u ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY value_rank;

-- name: d
-- Business question: Which acquisition channel brings the most active and valuable users?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS signups,
    COUNT(DISTINCT t.user_id) AS active_users,
    ROUND(100.0 * COUNT(DISTINCT t.user_id) / COUNT(DISTINCT u.user_id), 2) AS activation_pct,
    ROUND(SUM(t.amount) / COUNT(DISTINCT u.user_id), 2) AS value_per_signup_kes
FROM users AS u
LEFT JOIN clean_transactions AS t ON t.user_id = u.user_id
GROUP BY u.acquisition_channel
ORDER BY value_per_signup_kes DESC;

-- name: e
-- Business question: Who are the ten highest-value users?
SELECT
    u.user_id,
    u.county,
    COUNT(*)      AS transactions,
    SUM(t.amount) AS total_value_kes
FROM clean_transactions AS t
JOIN users AS u ON u.user_id = t.user_id
GROUP BY u.user_id, u.county
ORDER BY total_value_kes DESC, u.user_id
LIMIT 10;

-- name: f
-- Business question: Which county and channel combinations have more than 400 transactions?
SELECT
    u.county,
    u.acquisition_channel,
    COUNT(*)      AS transactions,
    SUM(t.amount) AS total_value_kes
FROM clean_transactions AS t
JOIN users AS u ON u.user_id = t.user_id
GROUP BY u.county, u.acquisition_channel
HAVING COUNT(*) > 400
ORDER BY transactions DESC;

-- name: g
-- Business question: How is monthly transaction value changing month over month?
WITH monthly AS (
    SELECT strftime('%Y-%m', txn_date) AS month, SUM(amount) AS value_kes
    FROM clean_transactions
    GROUP BY month
)
SELECT
    month,
    value_kes,
    ROUND(100.0 * (value_kes - LAG(value_kes) OVER (ORDER BY month))
          / LAG(value_kes) OVER (ORDER BY month), 2) AS mom_growth_pct,
    CASE WHEN month IN ('2026-01', '2026-06') THEN 'Partial month' ELSE 'Complete' END AS month_status
FROM monthly
ORDER BY month;

-- name: h
-- Business question: Is the monthly active user base growing or shrinking?
WITH monthly AS (
    SELECT strftime('%Y-%m', txn_date) AS month, COUNT(DISTINCT user_id) AS active_users
    FROM clean_transactions
    GROUP BY month
),
changes AS (
    SELECT month, active_users,
           active_users - LAG(active_users) OVER (ORDER BY month) AS change_users
    FROM monthly
)
SELECT
    month,
    active_users,
    change_users,
    CASE
        WHEN month IN ('2026-01', '2026-06') THEN 'Partial month'
        WHEN change_users > 0 THEN 'Growing'
        WHEN change_users < 0 THEN 'Shrinking'
        ELSE 'Flat'
    END AS trend
FROM changes
ORDER BY month;
