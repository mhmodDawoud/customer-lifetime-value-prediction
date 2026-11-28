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