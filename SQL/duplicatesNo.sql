SELECT
    COUNT_BIG(*) AS duplicate_groups,
    SUM(cnt - 1) AS extra_duplicate_rows
FROM (
    SELECT COUNT_BIG(*) AS cnt
    FROM dbo.transactions
    GROUP BY
        t_dat,
        customer_id,
        article_id,
        price,
        sales_channel_id
    HAVING COUNT_BIG(*) > 1
) AS duplicates;
GO