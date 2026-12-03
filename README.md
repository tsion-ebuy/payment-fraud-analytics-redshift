# Payment Fraud Analytics with Amazon Redshift

**84% of fraud losses in this dataset happen in a six-hour late-night window (22:00–04:00), and transactions of $500 or more are 1.2% of volume but 83% of losses.**

An end-to-end analytics project: 1.3 million card transactions loaded from Amazon S3 into Amazon Redshift Serverless, analyzed with SQL, and presented in a Tableau Public dashboard.

**[View the live dashboard](https://public.tableau.com/app/profile/tsion.gebreegziabher.ebuy/viz/PaymentFraudAnalytics_17962097087690/Dashboard1)**

![Dashboard](images/dashboard.png)

## Business question

Where and when does payment fraud concentrate, and which signals could a risk team turn into prevention rules?

## Architecture

```
CSV (Kaggle) → Amazon S3 → Redshift Serverless (COPY) → SQL analysis → CSV exports → Tableau Public
```

- **Storage:** raw CSV staged in an S3 bucket
- **Warehouse:** Amazon Redshift Serverless, loaded with `COPY` through an IAM role scoped to the bucket
- **Analysis:** six SQL analyses using CASE logic, date functions, CTEs and window functions (`LAG`, `SUM() OVER ()`)
- **Visualization:** Tableau Public dashboard with KPIs and five charts

## Key findings

| # | Finding |
|---|---|
| 1 | **Fraud is rare but costly.** 7,506 of 1,296,675 transactions (0.58%) were fraudulent, causing $3.99M in losses. The average fraudulent transaction was $531.32, about 7.9× the $67.66 average for legitimate ones. |
| 2 | **Losses are concentrated by category.** Four categories (shopping_net, shopping_pos, misc_net, grocery_pos) account for 93% of losses. Online categories are 16% of transactions but 61% of losses. |
| 3 | **Fraud peaks late at night.** 22:00–03:59 holds 24% of transactions but 85% of fraud cases and 84% of losses ($3.37M). The fraud rate in that window is 2.09%, about 18× the rest of the day. |
| 4 | **Risk climbs steeply with amount.** Transactions of $500+ are 1.2% of volume, but nearly 1 in 4 is fraudulent and they cause 83% of losses. |
| 5 | **Fraud comes in bursts.** Transactions less than an hour after the card's previous one are 16% of activity but 44% of fraud cases, with a fraud rate about 4× higher than slower activity. |
| 6 | **Rate alone can mislead.** December 2019 had a below-average fraud rate (0.42%) but the most fraud cases (592) and the highest monthly loss ($335K), because volume doubled. |

Small-dollar frauds (about $12 on average at gas stations and $15 in the $0–50 band) fit a **card-testing** pattern, where stolen cards are checked with tiny charges before larger purchases.

## Recommendations a risk team could test

1. **Step-up verification for high-value transactions between 22:00 and 04:00**, which targets the core of the losses while touching about a quarter of volume.
2. **Velocity checks** that flag cards making several transactions within an hour, especially online.
3. **Card-testing alerts** for a run of small charges followed by a large online purchase on the same card.

These effects likely overlap (for example, late-night bursts), so rules should be tested together rather than assuming their impact adds up.

## Data integrity

Every breakdown was reconciled back to the totals: category, amount-band and monthly results each sum to 1,296,675 transactions, 7,506 frauds and $3,988,088.61 in losses. The velocity analysis excludes each card's first transaction (983 rows), since it has no previous transaction to compare.

## SQL files

| File | What it does |
|---|---|
| [`00_create_and_load.sql`](sql/00_create_and_load.sql) | Creates the table, loads the CSV from S3 with `COPY`, and validates the load |
| [`01_baseline_kpis.sql`](sql/01_baseline_kpis.sql) | Overall fraud rate, loss, and average fraud vs. legitimate amount |
| [`02_fraud_by_category.sql`](sql/02_fraud_by_category.sql) | Fraud by merchant category, with each category's share of losses |
| [`03_fraud_by_hour.sql`](sql/03_fraud_by_hour.sql) | Fraud rate and loss by hour of day |
| [`04_fraud_by_amount.sql`](sql/04_fraud_by_amount.sql) | Fraud by transaction amount band |
| [`05_fraud_velocity.sql`](sql/05_fraud_velocity.sql) | Fraud by time since the card's previous transaction (CTE + `LAG`) |
| [`06_monthly_trend.sql`](sql/06_monthly_trend.sql) | Monthly trend with month-over-month rate change |

## Data note

The data is the simulated **Credit Card Transactions Fraud Detection Dataset** on Kaggle (generated with the Sparkov simulator, Jan 2019 – Jun 2020, training file only). It contains no real customer data. The time zone of the timestamps is not documented, so hour-of-day findings describe the dataset rather than a specific region.

## Tools

Amazon S3 · Amazon Redshift Serverless · SQL · Tableau Public
