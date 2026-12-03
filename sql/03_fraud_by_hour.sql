-- Fraud rate and loss by hour of day.
SELECT DATE_PART(hour, trans_ts)::INT                  AS hour_of_day,
       COUNT(*)                                        AS txns,
       SUM(is_fraud)                                   AS fraud_txns,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2)      AS fraud_rate_pct,
       SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END) AS fraud_loss_usd
FROM transactions
GROUP BY 1
ORDER BY 1;
