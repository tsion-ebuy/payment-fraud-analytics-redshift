-- Fraud rate and share of losses by transaction amount band.
SELECT CASE WHEN amt < 50   THEN '1: $0-50'
            WHEN amt < 200  THEN '2: $50-200'
            WHEN amt < 500  THEN '3: $200-500'
            WHEN amt < 1000 THEN '4: $500-1000'
            ELSE                 '5: $1000+'
       END                                             AS amount_band,
       COUNT(*)                                        AS txns,
       SUM(is_fraud)                                   AS fraud_txns,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2)      AS fraud_rate_pct,
       SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END) AS fraud_loss_usd,
       ROUND(100.0 * SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END)
             / SUM(SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END)) OVER (), 1)
                                                       AS pct_of_total_loss
FROM transactions
GROUP BY 1
ORDER BY 1;
