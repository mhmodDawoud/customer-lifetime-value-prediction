USE EcommerceDB;
GO

/* Overall customer activity. */
SELECT
    COUNT_BIG(*) AS transaction_rows,
    COUNT_BIG(DISTINCT customer_id) AS customers_with_transactions,
    COUNT(DISTINCT t_dat) AS active_transaction_dates
FROM dbo.transactions;
GO

/* Customer-level behavior. A purchase occasion is a distinct date, not an order. */
WITH CustomerSummary AS
(
    SELECT
        customer_id,
        COUNT_BIG(*) AS transaction_rows,
        COUNT(DISTINCT t_dat) AS purchase_days,
        COUNT(DISTINCT article_id) AS unique_articles,
        SUM(CAST(price AS DECIMAL(19,8))) AS total_spend,
        AVG(CAST(price AS DECIMAL(19,8))) AS average_row_price,
        MIN(t_dat) AS first_purchase_date,
        MAX(t_dat) AS last_purchase_date
    FROM dbo.transactions
    GROUP BY customer_id
)
SELECT TOP (100) *
FROM CustomerSummary
ORDER BY total_spend DESC;
GO

/* Distribution of distinct purchase days per customer. */
WITH CustomerDays AS
(
    SELECT customer_id, COUNT(DISTINCT t_dat) AS purchase_days
    FROM dbo.transactions
    GROUP BY customer_id
)
SELECT purchase_days, COUNT_BIG(*) AS customers
FROM CustomerDays
GROUP BY purchase_days
ORDER BY purchase_days;
GO

/* Customer profile joined to activity. */
WITH CustomerSummary AS
(
    SELECT
        customer_id,
        COUNT_BIG(*) AS transaction_rows,
        COUNT(DISTINCT t_dat) AS purchase_days,
        SUM(CAST(price AS DECIMAL(19,8))) AS total_spend
    FROM dbo.transactions
    GROUP BY customer_id
)
SELECT TOP (100)
    cs.customer_id,
    cs.transaction_rows,
    cs.purchase_days,
    cs.total_spend,
    c.age,
    c.club_member_status,
    c.fashion_news_frequency,
    c.Active,
    c.FN
FROM CustomerSummary AS cs
LEFT JOIN dbo.customers AS c ON c.customer_id = cs.customer_id
ORDER BY cs.total_spend DESC;
GO

/* Activity by sales channel. */
SELECT
    sales_channel_id,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT customer_id) AS distinct_customers,
    SUM(CAST(price AS DECIMAL(19,8))) AS total_spend
FROM dbo.transactions
GROUP BY sales_channel_id
ORDER BY sales_channel_id;
GO

/* Monthly sales trend. */
SELECT
    DATEFROMPARTS(YEAR(t_dat), MONTH(t_dat), 1) AS sales_month,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT customer_id) AS active_customers,
    COUNT(DISTINCT t_dat) AS active_days,
    SUM(CAST(price AS DECIMAL(19,8))) AS total_spend,
    AVG(CAST(price AS DECIMAL(19,8))) AS average_row_price
FROM dbo.transactions
GROUP BY DATEFROMPARTS(YEAR(t_dat), MONTH(t_dat), 1)
ORDER BY sales_month;
GO

/* Monthly sales by channel. */
SELECT
    DATEFROMPARTS(YEAR(t_dat), MONTH(t_dat), 1) AS sales_month,
    sales_channel_id,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT customer_id) AS active_customers,
    SUM(CAST(price AS DECIMAL(19,8))) AS total_spend
FROM dbo.transactions
GROUP BY DATEFROMPARTS(YEAR(t_dat), MONTH(t_dat), 1), sales_channel_id
ORDER BY sales_month, sales_channel_id;
GO

/* Top products by transaction-row count. */
SELECT TOP (20)
    t.article_id,
    a.prod_name,
    a.product_type_name,
    a.product_group_name,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT t.customer_id) AS unique_customers,
    SUM(CAST(t.price AS DECIMAL(19,8))) AS total_spend
FROM dbo.transactions AS t
LEFT JOIN dbo.articles AS a ON a.article_id = t.article_id
GROUP BY t.article_id, a.prod_name, a.product_type_name, a.product_group_name
ORDER BY transaction_rows DESC;
GO

/* Sales by product group. */
SELECT
    a.product_group_name,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT t.customer_id) AS unique_customers,
    SUM(CAST(t.price AS DECIMAL(19,8))) AS total_spend
FROM dbo.transactions AS t
LEFT JOIN dbo.articles AS a ON a.article_id = t.article_id
GROUP BY a.product_group_name
ORDER BY total_spend DESC;
GO

/* Joined preview without materializing a wide transactions_full table. */
SELECT TOP (100)
    t.t_dat,
    t.customer_id,
    c.age,
    c.club_member_status,
    t.article_id,
    a.prod_name,
    a.product_type_name,
    a.product_group_name,
    t.price,
    t.sales_channel_id
FROM dbo.transactions AS t
INNER JOIN dbo.customers AS c ON t.customer_id = c.customer_id
INNER JOIN dbo.articles AS a ON t.article_id = a.article_id
ORDER BY t.t_dat;
GO
