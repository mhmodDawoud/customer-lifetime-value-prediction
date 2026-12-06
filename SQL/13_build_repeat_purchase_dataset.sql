/*
File: 08_repeat_purchase_and_value_prediction_dataset.sql

Purpose:
Create a customer-snapshot dataset for:
1) Repeat purchase classification (at least one transaction row in the next 30 days)
2) Total purchase value regression (sum of normalized price in the next 30 days)
3) Average purchase value regression (total normalized spend divided by distinct
   purchase days in the next 30 days; a purchase-day proxy, NOT true average order
   value because the source has no order_id)

Source:
dbo.transactions_full

Feature window:
365 calendar days immediately BEFORE each snapshot date:
    t_dat >= DATEADD(DAY, -365, snapshot_date)
    t_dat < snapshot_date

Target window:
30 calendar days STARTING on the snapshot date:
    t_dat >= snapshot_date
    t_dat < DATEADD(DAY, 30, snapshot_date)

Snapshots:
First day of each month from 2019-09-01 through 2020-08-01.

Important:
- Run this after dbo.transactions_full has been created and validated.
- The script drops and recreates dbo.repeat_purchase_dataset.
- It processes one snapshot at a time to avoid building one enormous range join.
- This can still take time because transactions_full contains ~31.8 million rows.
- price in the H&M dataset is normalized, not a real currency amount.
- Customers are included in a snapshot only if they had at least one transaction
  during the previous 365-day feature window.
*/

USE EcommerceDB;
GO

SET NOCOUNT ON;
GO

IF OBJECT_ID('dbo.repeat_purchase_dataset', 'U') IS NOT NULL
    DROP TABLE dbo.repeat_purchase_dataset;
GO

CREATE TABLE dbo.repeat_purchase_dataset
(
    customer_id                  VARCHAR(64) NOT NULL,
    snapshot_date                 DATE NOT NULL,

    -- Customer information known by the snapshot date
    age                           TINYINT NULL,
    club_member_status            NVARCHAR(50) NULL,
    fashion_news_frequency        NVARCHAR(50) NULL,
    active_flag                   FLOAT NULL,
    fn_flag                       FLOAT NULL,

    -- Features calculated ONLY from the previous 365 days
    transaction_rows_365d         BIGINT NOT NULL,
    purchase_days_365d            INT NOT NULL,
    total_spend_365d              DECIMAL(19,8) NOT NULL,
    avg_row_price_365d            DECIMAL(19,8) NULL,
    unique_articles_365d          INT NOT NULL,
    recency_days                  INT NOT NULL,
    channel_1_rows_365d           BIGINT NOT NULL,
    channel_2_rows_365d           BIGINT NOT NULL,
    channel_1_ratio_365d           DECIMAL(10,6) NULL,

    -- Targets calculated ONLY from the following 30 days
    repeat_purchase_30d            BIT NOT NULL,
    purchase_value_30d             DECIMAL(19,8) NOT NULL,
    avg_purchase_value_30d         DECIMAL(19,8) NULL,
    purchase_rows_30d              BIGINT NOT NULL,
    purchase_days_30d              INT NOT NULL,
    unique_articles_30d            INT NOT NULL,

    CONSTRAINT PK_repeat_purchase_dataset
        PRIMARY KEY (customer_id, snapshot_date)
);
GO

DECLARE @SnapshotDate DATE = '2019-09-01';
DECLARE @LastSnapshotDate DATE = '2020-08-01';

WHILE @SnapshotDate <= @LastSnapshotDate
BEGIN
    PRINT CONCAT('Processing snapshot: ', CONVERT(VARCHAR(10), @SnapshotDate, 120));

    ;WITH FeatureAgg AS
    (
        SELECT
            customer_id,
            MAX(age) AS age,
            MAX(club_member_status) AS club_member_status,
            MAX(fashion_news_frequency) AS fashion_news_frequency,
            MAX(Active) AS active_flag,
            MAX(FN) AS fn_flag,

            COUNT_BIG(*) AS transaction_rows_365d,
            COUNT(DISTINCT t_dat) AS purchase_days_365d,
            SUM(CAST(price AS DECIMAL(19,8))) AS total_spend_365d,
            AVG(CAST(price AS DECIMAL(19,8))) AS avg_row_price_365d,
            COUNT(DISTINCT article_id) AS unique_articles_365d,
            DATEDIFF(DAY, MAX(t_dat), @SnapshotDate) AS recency_days,
            SUM(CASE WHEN sales_channel_id = 1 THEN CONVERT(BIGINT, 1) ELSE 0 END)
                AS channel_1_rows_365d,
            SUM(CASE WHEN sales_channel_id = 2 THEN CONVERT(BIGINT, 1) ELSE 0 END)
                AS channel_2_rows_365d
        FROM dbo.transactions_full
        WHERE t_dat >= DATEADD(DAY, -365, @SnapshotDate)
          AND t_dat < @SnapshotDate
        GROUP BY customer_id
    ),
    TargetAgg AS
    (
        SELECT
            customer_id,
            COUNT_BIG(*) AS purchase_rows_30d,
            COUNT(DISTINCT t_dat) AS purchase_days_30d,
            SUM(CAST(price AS DECIMAL(19,8))) AS purchase_value_30d,
            COUNT(DISTINCT article_id) AS unique_articles_30d
        FROM dbo.transactions_full
        WHERE t_dat >= @SnapshotDate
          AND t_dat < DATEADD(DAY, 30, @SnapshotDate)
        GROUP BY customer_id
    )
    INSERT INTO dbo.repeat_purchase_dataset
    (
        customer_id, snapshot_date,
        age, club_member_status, fashion_news_frequency, active_flag, fn_flag,
        transaction_rows_365d, purchase_days_365d, total_spend_365d,
        avg_row_price_365d, unique_articles_365d, recency_days,
        channel_1_rows_365d, channel_2_rows_365d, channel_1_ratio_365d,
        repeat_purchase_30d, purchase_value_30d, avg_purchase_value_30d,
        purchase_rows_30d, purchase_days_30d, unique_articles_30d
    )
    SELECT
        f.customer_id,
        @SnapshotDate,
        f.age,
        f.club_member_status,
        f.fashion_news_frequency,
        f.active_flag,
        f.fn_flag,

        f.transaction_rows_365d,
        f.purchase_days_365d,
        CAST(f.total_spend_365d AS DECIMAL(19,8)),
        CAST(f.avg_row_price_365d AS DECIMAL(19,8)),
        f.unique_articles_365d,
        f.recency_days,
        f.channel_1_rows_365d,
        f.channel_2_rows_365d,
        CAST(
            1.0 * f.channel_1_rows_365d /
            NULLIF(f.transaction_rows_365d, 0)
            AS DECIMAL(10,6)
        ),

        CAST(CASE WHEN t.customer_id IS NULL THEN 0 ELSE 1 END AS BIT),
        CAST(COALESCE(t.purchase_value_30d, 0) AS DECIMAL(19,8)),

        -- Proxy for average purchase value: total spend / distinct purchase days.
        -- NULL means no purchase day exists. This is NOT true average order value.
        CAST(
            t.purchase_value_30d / NULLIF(t.purchase_days_30d, 0)
            AS DECIMAL(19,8)
        ),

        COALESCE(t.purchase_rows_30d, 0),
        COALESCE(t.purchase_days_30d, 0),
        COALESCE(t.unique_articles_30d, 0)
    FROM FeatureAgg AS f
    LEFT JOIN TargetAgg AS t
        ON f.customer_id = t.customer_id;

    SET @SnapshotDate = DATEADD(MONTH, 1, @SnapshotDate);
END;
GO

-- Basic validation
SELECT
    COUNT_BIG(*) AS dataset_rows,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT snapshot_date) AS snapshot_count,
    MIN(snapshot_date) AS first_snapshot,
    MAX(snapshot_date) AS last_snapshot
FROM dbo.repeat_purchase_dataset;
GO

-- Classification target distribution
SELECT
    repeat_purchase_30d,
    COUNT_BIG(*) AS customer_snapshot_rows,
    CAST(
        100.0 * COUNT_BIG(*) /
        SUM(COUNT_BIG(*)) OVER ()
        AS DECIMAL(6,2)
    ) AS percentage
FROM dbo.repeat_purchase_dataset
GROUP BY repeat_purchase_30d
ORDER BY repeat_purchase_30d;
GO

-- Regression target summary: total value for all customer-snapshot rows
SELECT
    COUNT_BIG(*) AS total_rows,
    SUM(CASE WHEN repeat_purchase_30d = 1 THEN 1 ELSE 0 END) AS purchasing_rows,
    MIN(purchase_value_30d) AS min_total_value,
    AVG(purchase_value_30d) AS avg_total_value,
    MAX(purchase_value_30d) AS max_total_value
FROM dbo.repeat_purchase_dataset;
GO

-- Average purchase-day value proxy is defined only for customer-snapshot rows with purchases
SELECT
    COUNT_BIG(avg_purchase_value_30d) AS rows_with_defined_average,
    MIN(avg_purchase_value_30d) AS min_average_value,
    AVG(avg_purchase_value_30d) AS avg_average_value,
    MAX(avg_purchase_value_30d) AS max_average_value
FROM dbo.repeat_purchase_dataset
WHERE repeat_purchase_30d = 1;
GO

-- Preview
SELECT TOP (100) *
FROM dbo.repeat_purchase_dataset
ORDER BY snapshot_date, customer_id;
GO
