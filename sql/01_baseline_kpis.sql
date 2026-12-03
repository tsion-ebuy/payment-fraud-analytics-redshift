-- Baseline fraud KPIs: volume, fraud rate, dollar loss, and average fraud vs. legitimate amount.
SELECT COUNT(*)                                           AS total_txns,
       SUM(is_fraud)                                      AS fraud_txns,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 3)         AS fraud_rate_pct,
       SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END)    AS fraud_loss_usd,
       ROUND(AVG(CASE WHEN is_fraud = 1 THEN amt END), 2) AS avg_fraud_amt,
       ROUND(AVG(CASE WHEN is_fraud = 0 THEN amt END), 2) AS avg_legit_amt
FROM transactions;
