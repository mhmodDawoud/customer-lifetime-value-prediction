USE EcommerceDB;
GO

SELECT TOP 20
    customer_id,
    SUM(extra_rows) AS exact_duplicate_extra_rows
FROM
(
    SELECT
        customer_id,
        t_dat,
        article_id,
        price,
        sales_channel_id,
        COUNT_BIG(*) - 1 AS extra_rows
    FROM dbo.transactions
    GROUP BY
        customer_id,
        t_dat,
        article_id,
        price,
        sales_channel_id
    HAVING COUNT_BIG(*) > 1
) AS duplicates
GROUP BY customer_id
ORDER BY exact_duplicate_extra_rows DESC;


WITH UniqueTransactions AS
(
    SELECT
        price,
        ROW_NUMBER() OVER
        (
            PARTITION BY
                t_dat,
                customer_id,
                article_id,
                price,
                sales_channel_id
            ORDER BY (SELECT NULL)
        ) AS rn
    FROM dbo.transactions
)
SELECT
    SUM(price) AS original_total_spend,

    SUM(CASE
        WHEN rn = 1 THEN price
        ELSE 0
    END) AS spend_after_deduplication,

    SUM(CASE
        WHEN rn > 1 THEN price
        ELSE 0
    END) AS spend_from_extra_duplicate_rows
FROM UniqueTransactions;