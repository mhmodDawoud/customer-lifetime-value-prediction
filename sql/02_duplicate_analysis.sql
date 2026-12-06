USE EcommerceDB;
GO

/* Exact duplicate definition: all five transaction columns are identical. */
WITH DuplicateGroups AS
(
    SELECT
        t_dat,
        customer_id,
        article_id,
        price,
        sales_channel_id,
        COUNT_BIG(*) AS occurrences
    FROM dbo.transactions
    GROUP BY t_dat, customer_id, article_id, price, sales_channel_id
    HAVING COUNT_BIG(*) > 1
)
SELECT
    COUNT_BIG(*) AS duplicate_groups,
    COALESCE(SUM(occurrences), 0) AS rows_in_duplicate_groups,
    COALESCE(SUM(occurrences - 1), 0) AS extra_duplicate_rows
FROM DuplicateGroups;
GO

/* Distribution of duplicate group sizes. */
WITH DuplicateGroups AS
(
    SELECT COUNT_BIG(*) AS duplicate_count
    FROM dbo.transactions
    GROUP BY t_dat, customer_id, article_id, price, sales_channel_id
    HAVING COUNT_BIG(*) > 1
)
SELECT duplicate_count, COUNT_BIG(*) AS number_of_groups
FROM DuplicateGroups
GROUP BY duplicate_count
ORDER BY duplicate_count;
GO

/* Largest exact duplicate groups. */
SELECT TOP (10)
    t_dat, customer_id, article_id, price, sales_channel_id,
    COUNT_BIG(*) AS duplicate_count
FROM dbo.transactions
GROUP BY t_dat, customer_id, article_id, price, sales_channel_id
HAVING COUNT_BIG(*) > 1
ORDER BY duplicate_count DESC;
GO

/* Same customer/date with multiple articles is not automatically a duplicate. */
SELECT TOP (20)
    customer_id,
    t_dat,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT article_id) AS distinct_articles
FROM dbo.transactions
GROUP BY customer_id, t_dat
HAVING COUNT_BIG(*) > 1
ORDER BY transaction_rows DESC;
GO

/* Repeated same article/customer/date candidates; inspect before interpreting. */
SELECT TOP (20)
    customer_id, t_dat, article_id, sales_channel_id,
    COUNT_BIG(*) AS occurrences
FROM dbo.transactions
GROUP BY customer_id, t_dat, article_id, sales_channel_id
HAVING COUNT_BIG(*) > 1
ORDER BY occurrences DESC;
GO

/* Customers most affected by extra exact duplicate rows. */
WITH DuplicateRows AS
(
    SELECT
        customer_id,
        price,
        COUNT_BIG(*) - 1 AS extra_rows
    FROM dbo.transactions
    GROUP BY t_dat, customer_id, article_id, price, sales_channel_id
    HAVING COUNT_BIG(*) > 1
)
SELECT TOP (20)
    customer_id,
    SUM(extra_rows) AS exact_duplicate_extra_rows
FROM DuplicateRows
GROUP BY customer_id
ORDER BY exact_duplicate_extra_rows DESC;
GO

/* Spend represented by duplicate rows; this is diagnostic, not a cleaning step. */
WITH NumberedRows AS
(
    SELECT
        price,
        ROW_NUMBER() OVER
        (
            PARTITION BY t_dat, customer_id, article_id, price, sales_channel_id
            ORDER BY (SELECT NULL)
        ) AS row_number_in_group
    FROM dbo.transactions
)
SELECT
    SUM(price) AS original_total_spend,
    SUM(CASE WHEN row_number_in_group = 1 THEN price ELSE 0 END) AS spend_after_deduplication,
    SUM(CASE WHEN row_number_in_group > 1 THEN price ELSE 0 END) AS spend_from_extra_duplicate_rows
FROM NumberedRows;
GO
