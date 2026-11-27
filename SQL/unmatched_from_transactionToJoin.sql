USE EcommerceDB;
GO

-- 1. Check unmatched customers
SELECT
    COUNT_BIG(*) AS unmatched_customers
FROM (
    SELECT DISTINCT customer_id
    FROM dbo.transactions
) AS t
LEFT JOIN dbo.customers AS c
    ON c.customer_id = t.customer_id
WHERE c.customer_id IS NULL;
GO

-- 2. Check unmatched articles
SELECT
    COUNT_BIG(*) AS unmatched_articles
FROM (
    SELECT DISTINCT article_id
    FROM dbo.transactions
) AS t
LEFT JOIN dbo.articles AS a
    ON a.article_id = t.article_id
WHERE a.article_id IS NULL;
GO