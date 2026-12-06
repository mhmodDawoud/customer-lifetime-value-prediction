USE EcommerceDB;
GO

IF OBJECT_ID('dbo.repeat_purchase_dataset', 'U') IS NULL
BEGIN
    THROW 50001, 'Run 05_build_snapshot_dataset.sql first.', 1;
END;
GO

SELECT COUNT_BIG(*) AS total_rows
FROM dbo.repeat_purchase_dataset;
GO

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'repeat_purchase_dataset'
ORDER BY ORDINAL_POSITION;
GO

SELECT
    snapshot_date,
    COUNT_BIG(*) AS rows_count,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM dbo.repeat_purchase_dataset
GROUP BY snapshot_date
ORDER BY snapshot_date;
GO

SELECT TOP (20)
    snapshot_date,
    customer_id,
    COUNT_BIG(*) AS duplicate_rows
FROM dbo.repeat_purchase_dataset
GROUP BY snapshot_date, customer_id
HAVING COUNT_BIG(*) > 1;
GO

SELECT
    any_purchase_30d,
    COUNT_BIG(*) AS rows_count,
    CAST(100.0 * COUNT_BIG(*) / SUM(COUNT_BIG(*)) OVER () AS DECIMAL(6,2)) AS percentage
FROM dbo.repeat_purchase_dataset
GROUP BY any_purchase_30d
ORDER BY any_purchase_30d;
GO

SELECT
    SUM(CASE WHEN any_purchase_30d = 0 AND purchase_value_30d <> 0 THEN 1 ELSE 0 END)
        AS no_purchase_nonzero_value,
    SUM(CASE WHEN any_purchase_30d = 1 AND purchase_value_30d <= 0 THEN 1 ELSE 0 END)
        AS purchase_nonpositive_value,
    SUM(CASE WHEN any_purchase_30d = 0 AND avg_purchase_value_30d IS NOT NULL THEN 1 ELSE 0 END)
        AS no_purchase_nonnull_average,
    SUM(CASE WHEN any_purchase_30d = 1 AND avg_purchase_value_30d IS NULL THEN 1 ELSE 0 END)
        AS purchase_null_average
FROM dbo.repeat_purchase_dataset;
GO
