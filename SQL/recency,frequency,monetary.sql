SELECT
    recency_score,
    MIN(recency_days) AS min_recency,
    MAX(recency_days) AS max_recency,
    AVG(CAST(recency_days AS FLOAT)) AS avg_recency
FROM dbo.customer_rfm_scores
GROUP BY recency_score
ORDER BY recency_score DESC;

SELECT
    frequency_score,
    MIN(frequency_purchase_days) AS min_frequency,
    MAX(frequency_purchase_days) AS max_frequency,
    AVG(CAST(frequency_purchase_days AS FLOAT)) AS avg_frequency
FROM dbo.customer_rfm_scores
GROUP BY frequency_score
ORDER BY frequency_score;

SELECT
    monetary_score,
    MIN(monetary) AS min_monetary,
    MAX(monetary) AS max_monetary,
    AVG(CAST(monetary AS FLOAT)) AS avg_monetary
FROM dbo.customer_rfm_scores
GROUP BY monetary_score
ORDER BY monetary_score;