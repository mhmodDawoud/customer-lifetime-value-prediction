SELECT TOP 20
    customer_id,
    recency_days,
    frequency_purchase_days,
    monetary
FROM dbo.customer_features_rfm
ORDER BY monetary DESC;