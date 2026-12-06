SELECT
    duplicate_count,
    COUNT(*) AS number_of_groups
FROM (
    SELECT
        COUNT_BIG(*) AS duplicate_count
    FROM dbo.transactions
    GROUP BY
        t_dat,
        customer_id,
        article_id,
        price,
        sales_channel_id
    HAVING COUNT_BIG(*) > 1
) AS duplicate_groups
GROUP BY duplicate_count
ORDER BY duplicate_count;
GO