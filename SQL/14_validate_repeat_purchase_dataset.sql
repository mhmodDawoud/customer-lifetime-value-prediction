USE EcommerceDB;
GO

SELECT
    COUNT_BIG(*) AS total_rows
FROM dbo.repeat_purchase_dataset;

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'repeat_purchase_dataset'
ORDER BY ORDINAL_POSITION;

SELECT
    snapshot_date,
    COUNT_BIG(*) AS rows_count,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM dbo.repeat_purchase_dataset
GROUP BY snapshot_date
ORDER BY snapshot_date;

SELECT TOP 20
    snapshot_date,
    customer_id,
    COUNT(*) AS duplicate_rows
FROM dbo.repeat_purchase_dataset
GROUP BY snapshot_date, customer_id
HAVING COUNT(*) > 1;

SELECT
    repeat_purchase_30d,
    COUNT_BIG(*) AS rows_count,
    CAST(
        100.0 * COUNT_BIG(*) /
        SUM(COUNT_BIG(*)) OVER ()
        AS DECIMAL(6,2)
    ) AS percentage
FROM dbo.repeat_purchase_dataset
GROUP BY repeat_purchase_30d;

SELECT
    SUM(CASE
        WHEN repeat_purchase_30d = 0
         AND purchase_value_30d <> 0
        THEN 1 ELSE 0
    END) AS zero_label_nonzero_value,

    SUM(CASE
        WHEN repeat_purchase_30d = 1
         AND purchase_value_30d <= 0
        THEN 1 ELSE 0
    END) AS positive_label_nonpositive_value,

    SUM(CASE
        WHEN repeat_purchase_30d = 0
         AND avg_purchase_value_30d IS NOT NULL
        THEN 1 ELSE 0
    END) AS zero_label_nonnull_avg,

    SUM(CASE
        WHEN repeat_purchase_30d = 1
         AND avg_purchase_value_30d IS NULL
        THEN 1 ELSE 0
    END) AS positive_label_null_avg
FROM dbo.repeat_purchase_dataset;

