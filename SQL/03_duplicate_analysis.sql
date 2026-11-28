USE EcommerceDB;
GO

/*
Purpose:
- Distinguish exact duplicate rows from multiple legitimate product rows
  belonging to the same customer on the same date.
- This is an analysis-only script. It does NOT delete records.

Performance note:
- Exact duplicate detection groups the full 31M-row transaction table and
  can take time. Run it once during off-peak time.
*/

-- A. Overall row count and basic duplicate key summary.
-- Exact duplicate definition: all five transaction columns are identical.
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
    GROUP BY
        t_dat,
        customer_id,
        article_id,
        price,
        sales_channel_id
    HAVING COUNT_BIG(*) > 1
)
SELECT
    COUNT_BIG(*) AS duplicate_groups,
    COALESCE(SUM(occurrences), 0) AS rows_in_duplicate_groups,
    COALESCE(SUM(occurrences - 1), 0) AS extra_duplicate_rows
FROM DuplicateGroups;
GO

-- B. Same customer + date with multiple rows.
-- These are NOT automatically duplicates: a customer can buy several articles.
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

-- C. Repeated same article for the same customer on the same date.
-- Investigate; do not automatically remove.
SELECT TOP (20)
    customer_id,
    t_dat,
    article_id,
    sales_channel_id,
    COUNT_BIG(*) AS occurrences
FROM dbo.transactions
GROUP BY customer_id, t_dat, article_id, sales_channel_id
HAVING COUNT_BIG(*) > 1
ORDER BY occurrences DESC;
GO
