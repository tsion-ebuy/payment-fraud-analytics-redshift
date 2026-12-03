-- Fraud rate, dollar loss, and share of total loss by merchant category.
-- Uses a window function over an aggregate to compute each category's share of losses.
SELECT category,
       COUNT(*)                                          AS txns,
       SUM(is_fraud)                                     AS fraud_txns,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2)        AS fraud_rate_pct,
       SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END)   AS fraud_loss_usd,
       ROUND(100.0 * SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END)
             / SUM(SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END)) OVER (), 1)
                                                         AS pct_of_total_loss
FROM transactions
GROUP BY category
ORDER BY fraud_rate_pct DESC;
