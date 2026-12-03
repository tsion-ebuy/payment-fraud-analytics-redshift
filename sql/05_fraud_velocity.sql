-- Velocity: fraud rate by time since the same card's previous transaction.
-- LAG() looks back to the card's prior transaction; each card's first transaction is excluded.
WITH ordered AS (
  SELECT cc_num,
         trans_ts,
         amt,
         is_fraud,
         DATEDIFF(minute,
                  LAG(trans_ts) OVER (PARTITION BY cc_num ORDER BY trans_ts),
                  trans_ts) AS mins_since_prev
  FROM transactions
)
SELECT CASE WHEN mins_since_prev < 10   THEN '1: under 10 min'
            WHEN mins_since_prev < 60   THEN '2: 10-60 min'
            WHEN mins_since_prev < 360  THEN '3: 1-6 hrs'
            WHEN mins_since_prev < 1440 THEN '4: 6-24 hrs'
            ELSE                             '5: over 24 hrs'
       END                                        AS gap_since_prev_txn,
       COUNT(*)                                   AS txns,
       SUM(is_fraud)                              AS fraud_txns,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS fraud_rate_pct
FROM ordered
WHERE mins_since_prev IS NOT NULL
GROUP BY 1
ORDER BY 1;
