USE EcommerceDB;
GO

SELECT
    COUNT_BIG(*) AS total_transactions,

    MIN(t_dat) AS first_transaction_date,
    MAX(t_dat) AS last_transaction_date,

    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,

    SUM(CASE WHEN price <= 0 THEN 1 ELSE 0 END)
        AS non_positive_prices,

    SUM(CASE WHEN sales_channel_id NOT IN (1, 2)
        THEN 1 ELSE 0 END) AS invalid_channels

FROM dbo.transactions;
GO