USE EcommerceDB;
GO

/* The source project used 2020-09-23, the day after its last transaction. */
DECLARE @ReferenceDate DATE = '2020-09-23';

IF OBJECT_ID('dbo.customer_features_rfm', 'U') IS NOT NULL
    DROP TABLE dbo.customer_features_rfm;

WITH CustomerFeatures AS
(
    SELECT
        customer_id,
        COUNT_BIG(*) AS transaction_rows,
        COUNT(DISTINCT t_dat) AS frequency_purchase_days,
        COUNT(DISTINCT article_id) AS unique_articles,
        SUM(CAST(price AS DECIMAL(19, 8))) AS monetary,
        AVG(CAST(price AS DECIMAL(19, 8))) AS average_row_price,
        MIN(t_dat) AS first_purchase_date,
        MAX(t_dat) AS last_purchase_date,
        COUNT(DISTINCT sales_channel_id) AS channels_used
    FROM dbo.transactions_slim
    WHERE t_dat < @ReferenceDate
    GROUP BY customer_id
)
SELECT
    cf.customer_id,
    DATEDIFF(DAY, cf.last_purchase_date, @ReferenceDate) AS recency_days,
    cf.frequency_purchase_days,
    cf.monetary,
    cf.transaction_rows,
    cf.unique_articles,
    cf.average_row_price,
    cf.first_purchase_date,
    cf.last_purchase_date,
    DATEDIFF(DAY, cf.first_purchase_date, cf.last_purchase_date) AS customer_observed_span_days,
    cf.channels_used,
    c.age,
    c.club_member_status,
    c.fashion_news_frequency,
    c.Active,
    c.FN
INTO dbo.customer_features_rfm
FROM CustomerFeatures AS cf
LEFT JOIN dbo.customers AS c ON c.customer_id = cf.customer_id;
GO

SELECT COUNT_BIG(*) AS customer_feature_rows
FROM dbo.customer_features_rfm;
GO

SELECT TOP (100) *
FROM dbo.customer_features_rfm
ORDER BY monetary DESC;
GO

SELECT
    MIN(frequency_purchase_days) AS min_frequency,
    MAX(frequency_purchase_days) AS max_frequency,
    MIN(recency_days) AS min_recency,
    MAX(recency_days) AS max_recency,
    MIN(monetary) AS min_monetary,
    MAX(monetary) AS max_monetary,
    AVG(CAST(frequency_purchase_days AS FLOAT)) AS avg_frequency,
    AVG(CAST(recency_days AS FLOAT)) AS avg_recency,
    AVG(CAST(monetary AS FLOAT)) AS avg_monetary
FROM dbo.customer_features_rfm;
GO

IF OBJECT_ID('dbo.customer_rfm_scores', 'U') IS NOT NULL
    DROP TABLE dbo.customer_rfm_scores;
GO

WITH RFM AS
(
    SELECT
        customer_id,
        recency_days,
        frequency_purchase_days,
        monetary,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS recency_score,
        NTILE(5) OVER (ORDER BY frequency_purchase_days ASC) AS frequency_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS monetary_score
    FROM dbo.customer_features_rfm
)
SELECT
    customer_id,
    recency_days,
    frequency_purchase_days,
    monetary,
    recency_score,
    frequency_score,
    monetary_score,
    CONCAT(recency_score, frequency_score, monetary_score) AS rfm_segment_code
INTO dbo.customer_rfm_scores
FROM RFM;
GO

SELECT TOP (100) *
FROM dbo.customer_rfm_scores
ORDER BY recency_score + frequency_score + monetary_score DESC, monetary DESC;
GO

SELECT
    rfm_segment_code,
    COUNT_BIG(*) AS customers
FROM dbo.customer_rfm_scores
GROUP BY rfm_segment_code
ORDER BY customers DESC;
GO

SELECT
    recency_score,
    MIN(recency_days) AS min_recency,
    MAX(recency_days) AS max_recency,
    AVG(CAST(recency_days AS FLOAT)) AS avg_recency
FROM dbo.customer_rfm_scores
GROUP BY recency_score
ORDER BY recency_score DESC;
GO

SELECT
    frequency_score,
    MIN(frequency_purchase_days) AS min_frequency,
    MAX(frequency_purchase_days) AS max_frequency,
    AVG(CAST(frequency_purchase_days AS FLOAT)) AS avg_frequency
FROM dbo.customer_rfm_scores
GROUP BY frequency_score
ORDER BY frequency_score;
GO

SELECT
    monetary_score,
    MIN(monetary) AS min_monetary,
    MAX(monetary) AS max_monetary,
    AVG(CAST(monetary AS FLOAT)) AS avg_monetary
FROM dbo.customer_rfm_scores
GROUP BY monetary_score
ORDER BY monetary_score;
GO
