-- Create the transactions table and load the raw CSV from S3 into Redshift Serverless.
CREATE TABLE transactions (
  row_id BIGINT,
  trans_ts TIMESTAMP,
  cc_num BIGINT,
  merchant VARCHAR(100),
  category VARCHAR(50),
  amt DECIMAL(10,2),
  first_name VARCHAR(50),
  last_name VARCHAR(50),
  gender CHAR(1),
  street VARCHAR(100),
  city VARCHAR(60),
  state CHAR(2),
  zip INT,
  lat FLOAT,
  lon FLOAT,
  city_pop INT,
  job VARCHAR(100),
  dob DATE,
  trans_num VARCHAR(40),
  unix_time BIGINT,
  merch_lat FLOAT,
  merch_long FLOAT,
  is_fraud SMALLINT
);

COPY transactions
FROM 's3://YOUR-BUCKET/fraudTrain.csv'
IAM_ROLE default
CSV
IGNOREHEADER 1
TIMEFORMAT 'auto'
DATEFORMAT 'auto';

-- Validate the load
SELECT COUNT(*)      AS total_rows,
       SUM(is_fraud) AS fraud_rows,
       MIN(trans_ts) AS first_txn,
       MAX(trans_ts) AS last_txn
FROM transactions;
