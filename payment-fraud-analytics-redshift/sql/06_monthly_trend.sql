-- Monthly fraud trend with month-over-month change in fraud rate (percentage points).
WITH monthly AS (
  SELECT DATE_TRUNC('month', trans_ts)::DATE             AS month,
         COUNT(*)                                        AS txns,
         SUM(is_fraud)                                   AS fraud_txns,
         SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END) AS fraud_loss_usd
  FROM transactions
  GROUP BY 1
)
SELECT month,
       txns,
       fraud_txns,
       ROUND(100.0 * fraud_txns / txns, 3)                AS fraud_rate_pct,
       fraud_loss_usd,
       ROUND(100.0 * fraud_txns / txns
             - 100.0 * LAG(fraud_txns) OVER (ORDER BY month)
                     / LAG(txns)       OVER (ORDER BY month), 3)
                                                          AS rate_change_pts
FROM monthly
ORDER BY month;
