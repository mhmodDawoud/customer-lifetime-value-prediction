USE EcommerceDB;
GO

/*
Create a narrow equivalent of the prior transactions_full table for repeated
date-window aggregations. The original table used INNER JOINs to customers and
articles; keep those joins here so unmatched transaction IDs remain excluded.
The script rebuilds dbo.transactions_slim when rerun.
*/
IF OBJECT_ID('dbo.transactions_slim', 'U') IS NOT NULL
    DROP TABLE dbo.transactions_slim;
GO

SELECT
    t.t_dat,
    t.customer_id,
    t.article_id,
    t.price,
    t.sales_channel_id
INTO dbo.transactions_slim
FROM dbo.transactions AS t
INNER JOIN dbo.customers AS c ON c.customer_id = t.customer_id
INNER JOIN dbo.articles AS a ON a.article_id = t.article_id;
GO

CREATE CLUSTERED INDEX CX_transactions_slim_t_dat_customer_id
    ON dbo.transactions_slim (t_dat, customer_id);
GO

SELECT
    COUNT_BIG(*) AS slim_rows,
    MIN(t_dat) AS first_transaction_date,
    MAX(t_dat) AS last_transaction_date
FROM dbo.transactions_slim;
GO

SELECT TOP (20) *
FROM dbo.transactions_slim
ORDER BY t_dat, customer_id;
GO
