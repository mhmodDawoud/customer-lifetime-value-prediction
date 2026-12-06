USE EcommerceDB;
GO

/*
Purpose:
- Analyze sales trends by month, channel, and product.
- Monetary values are sums of the dataset's price field.
*/

-- A. Monthly transaction-row and spending trend.
SELECT
    DATEFROMPARTS(YEAR(t_dat), MONTH(t_dat), 1) AS sales_month,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT customer_id) AS active_customers,
    COUNT(DISTINCT t_dat) AS active_days,
    SUM(CAST(price AS DECIMAL(19, 8))) AS total_spend,
    AVG(CAST(price AS DECIMAL(19, 8))) AS average_row_price
FROM dbo.transactions
GROUP BY DATEFROMPARTS(YEAR(t_dat), MONTH(t_dat), 1)
ORDER BY sales_month;
GO

-- B. Monthly performance by sales channel.
SELECT
    DATEFROMPARTS(YEAR(t_dat), MONTH(t_dat), 1) AS sales_month,
    sales_channel_id,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT customer_id) AS active_customers,
    SUM(CAST(price AS DECIMAL(19, 8))) AS total_spend
FROM dbo.transactions
GROUP BY
    DATEFROMPARTS(YEAR(t_dat), MONTH(t_dat), 1),
    sales_channel_id
ORDER BY sales_month, sales_channel_id;
GO

-- C. Top 20 products by transaction-row count.
SELECT TOP (20)
    t.article_id,
    a.prod_name,
    a.product_type_name,
    a.product_group_name,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT t.customer_id) AS unique_customers,
    SUM(CAST(t.price AS DECIMAL(19, 8))) AS total_spend
FROM dbo.transactions AS t
LEFT JOIN dbo.articles AS a
    ON a.article_id = t.article_id
GROUP BY
    t.article_id,
    a.prod_name,
    a.product_type_name,
    a.product_group_name
ORDER BY transaction_rows DESC;
GO

-- D. Sales by product group.
SELECT
    a.product_group_name,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT t.customer_id) AS unique_customers,
    SUM(CAST(t.price AS DECIMAL(19, 8))) AS total_spend
FROM dbo.transactions AS t
LEFT JOIN dbo.articles AS a
    ON a.article_id = t.article_id
GROUP BY a.product_group_name
ORDER BY total_spend DESC;
GO
