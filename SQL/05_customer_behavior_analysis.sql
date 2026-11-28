USE EcommerceDB;
GO

/*
Purpose:
- Understand customer-level behavior using the transaction fact table.
- Uses transactions rather than transactions_full to avoid repeatedly
  scanning the wider joined table.
*/

-- A. Overall customer activity.
SELECT
    COUNT_BIG(*) AS transaction_rows,
    COUNT_BIG(DISTINCT customer_id) AS customers_with_transactions,
    COUNT_BIG(DISTINCT t_dat) AS active_transaction_dates
FROM dbo.transactions;
GO

-- B. Customer-level summary.
-- A "purchase occasion" is defined as a distinct transaction date,
-- NOT an order/invoice (the dataset has no order_id).
WITH CustomerSummary AS
(
    SELECT
        customer_id,
        COUNT_BIG(*) AS transaction_rows,
        COUNT(DISTINCT t_dat) AS purchase_days,
        COUNT(DISTINCT article_id) AS unique_articles,
        SUM(CAST(price AS DECIMAL(19, 8))) AS total_spend,
        AVG(CAST(price AS DECIMAL(19, 8))) AS average_row_price,
        MIN(t_dat) AS first_purchase_date,
        MAX(t_dat) AS last_purchase_date
    FROM dbo.transactions
    GROUP BY customer_id
)
SELECT TOP (100)
    customer_id,
    transaction_rows,
    purchase_days,
    unique_articles,
    total_spend,
    average_row_price,
    first_purchase_date,
    last_purchase_date
FROM CustomerSummary
ORDER BY total_spend DESC;
GO

-- C. Distribution of purchase days per customer.
WITH CustomerDays AS
(
    SELECT customer_id, COUNT(DISTINCT t_dat) AS purchase_days
    FROM dbo.transactions
    GROUP BY customer_id
)
SELECT
    purchase_days,
    COUNT_BIG(*) AS customers
FROM CustomerDays
GROUP BY purchase_days
ORDER BY purchase_days;
GO

-- D. Customer profile joined to customer-level activity.
WITH CustomerSummary AS
(
    SELECT
        customer_id,
        COUNT_BIG(*) AS transaction_rows,
        COUNT(DISTINCT t_dat) AS purchase_days,
        SUM(CAST(price AS DECIMAL(19, 8))) AS total_spend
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
LEFT JOIN dbo.customers AS c
    ON c.customer_id = cs.customer_id
ORDER BY cs.total_spend DESC;
GO

-- E. Activity by sales channel.
SELECT
    sales_channel_id,
    COUNT_BIG(*) AS transaction_rows,
    COUNT(DISTINCT customer_id) AS distinct_customers,
    SUM(CAST(price AS DECIMAL(19, 8))) AS total_spend
FROM dbo.transactions
GROUP BY sales_channel_id
ORDER BY sales_channel_id;
GO
