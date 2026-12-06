USE EcommerceDB;
GO

/*
Purpose:
- Final validation of the three source tables and the joined table.
- Read-only checks; no data is modified.
*/

-- A. Table row counts.
SELECT 'transactions' AS table_name, COUNT_BIG(*) AS row_count FROM dbo.transactions
UNION ALL
SELECT 'customers', COUNT_BIG(*) FROM dbo.customers
UNION ALL
SELECT 'articles', COUNT_BIG(*) FROM dbo.articles;
GO

-- B. Transaction required-field and value checks.
SELECT
    COUNT_BIG(*) AS total_rows,
    SUM(CASE WHEN t_dat IS NULL THEN 1 ELSE 0 END) AS null_dates,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_ids,
    SUM(CASE WHEN article_id IS NULL THEN 1 ELSE 0 END) AS null_article_ids,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS null_prices,
    SUM(CASE WHEN price <= 0 THEN 1 ELSE 0 END) AS non_positive_prices,
    SUM(CASE WHEN sales_channel_id IS NULL THEN 1 ELSE 0 END) AS null_channels,
    SUM(CASE WHEN sales_channel_id NOT IN (1, 2) OR sales_channel_id IS NULL
             THEN 1 ELSE 0 END) AS invalid_or_null_channels,
    MIN(t_dat) AS first_transaction_date,
    MAX(t_dat) AS last_transaction_date,
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price
FROM dbo.transactions;
GO

-- C. Customer key uniqueness.
SELECT
    COUNT_BIG(*) AS customer_rows,
    COUNT_BIG(DISTINCT customer_id) AS distinct_customer_ids,
    COUNT_BIG(*) - COUNT_BIG(DISTINCT customer_id) AS duplicate_customer_key_rows
FROM dbo.customers;
GO

-- D. Article key uniqueness.
SELECT
    COUNT_BIG(*) AS article_rows,
    COUNT_BIG(DISTINCT article_id) AS distinct_article_ids,
    COUNT_BIG(*) - COUNT_BIG(DISTINCT article_id) AS duplicate_article_key_rows
FROM dbo.articles;
GO

-- E. Customer categorical values and age range.
SELECT club_member_status, COUNT_BIG(*) AS row_count
FROM dbo.customers
GROUP BY club_member_status
ORDER BY row_count DESC;
GO

SELECT fashion_news_frequency, COUNT_BIG(*) AS row_count
FROM dbo.customers
GROUP BY fashion_news_frequency
ORDER BY row_count DESC;
GO

SELECT
    MIN(age) AS min_age,
    MAX(age) AS max_age,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) AS missing_age,
    SUM(CASE WHEN age < 0 OR age > 100 THEN 1 ELSE 0 END) AS suspicious_age_rows
FROM dbo.customers;
GO

-- F. Unmatched transaction keys.
SELECT COUNT_BIG(*) AS unmatched_customer_ids
FROM
(
    SELECT DISTINCT customer_id
    FROM dbo.transactions
    WHERE customer_id IS NOT NULL
) AS t
LEFT JOIN dbo.customers AS c
    ON c.customer_id = t.customer_id
WHERE c.customer_id IS NULL;
GO

SELECT COUNT_BIG(*) AS unmatched_article_ids
FROM
(
    SELECT DISTINCT article_id
    FROM dbo.transactions
    WHERE article_id IS NOT NULL
) AS t
LEFT JOIN dbo.articles AS a
    ON a.article_id = t.article_id
WHERE a.article_id IS NULL;
GO

-- G. Joined-table validation, if transactions_full has already been created.
IF OBJECT_ID('dbo.transactions_full', 'U') IS NOT NULL
BEGIN
    SELECT
        COUNT_BIG(*) AS joined_rows,
        MIN(t_dat) AS first_date,
        MAX(t_dat) AS last_date
    FROM dbo.transactions_full;
END;
GO
