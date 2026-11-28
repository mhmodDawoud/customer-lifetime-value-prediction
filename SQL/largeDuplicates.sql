SELECT TOP 10
    t_dat,
    customer_id,
    article_id,
    price,
    sales_channel_id,
    COUNT_BIG(*) AS duplicate_count
FROM dbo.transactions
GROUP BY
    t_dat,
    customer_id,
    article_id,
    price,
    sales_channel_id
HAVING COUNT_BIG(*) > 1
ORDER BY duplicate_count DESC;
GO