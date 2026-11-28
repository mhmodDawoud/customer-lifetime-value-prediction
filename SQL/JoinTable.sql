USE EcommerceDB;
GO

-- Check row count
SELECT COUNT_BIG(*) AS total_rows
FROM dbo.transactions_full;
GO

-- Check columns
SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'transactions_full'
ORDER BY ORDINAL_POSITION;
GO

-- Preview the data
SELECT TOP 20 *
FROM dbo.transactions_full;
GO 