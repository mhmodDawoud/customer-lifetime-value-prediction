/*
Purpose:
    Create and load the three source tables used by the project.

Run notes:
    1. Create the EcommerceDB database before running this script.
    2. Enable SQLCMD Mode in SSMS, or pass RAW_DATA_DIR with sqlcmd -v.
    3. RAW_DATA_DIR must be a path visible to the SQL Server service account.
    4. BULK INSERT CSV mode requires SQL Server 2017 or newer.

The tables are not truncated automatically. A non-empty table is skipped so
re-running this script does not append duplicate rows. If an import stops
partway through, inspect the table and clean it deliberately before retrying.
*/

:setvar RAW_DATA_DIR "C:\path\to\data\raw"

USE EcommerceDB;
GO

IF OBJECT_ID('dbo.articles', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.articles
    (
        article_id                      VARCHAR(10) NOT NULL PRIMARY KEY,
        product_code                    VARCHAR(10) NULL,
        prod_name                       NVARCHAR(500) NULL,
        product_type_no                 INT NULL,
        product_type_name               NVARCHAR(200) NULL,
        product_group_name              NVARCHAR(200) NULL,
        graphical_appearance_no         INT NULL,
        graphical_appearance_name       NVARCHAR(200) NULL,
        colour_group_code               VARCHAR(10) NULL,
        colour_group_name               NVARCHAR(200) NULL,
        perceived_colour_value_id       INT NULL,
        perceived_colour_value_name     NVARCHAR(200) NULL,
        perceived_colour_master_id      INT NULL,
        perceived_colour_master_name    NVARCHAR(200) NULL,
        department_no                   INT NULL,
        department_name                 NVARCHAR(200) NULL,
        index_code                      VARCHAR(10) NULL,
        index_name                      NVARCHAR(200) NULL,
        index_group_no                  INT NULL,
        index_group_name                NVARCHAR(200) NULL,
        section_no                      INT NULL,
        section_name                    NVARCHAR(200) NULL,
        garment_group_no                INT NULL,
        garment_group_name              NVARCHAR(200) NULL,
        detail_desc                     NVARCHAR(MAX) NULL
    );
END;
GO

IF OBJECT_ID('dbo.customers', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.customers
    (
        customer_id             VARCHAR(64) NOT NULL PRIMARY KEY,
        FN                      BIT NULL,
        Active                  BIT NULL,
        club_member_status      NVARCHAR(50) NULL,
        fashion_news_frequency  NVARCHAR(50) NULL,
        age                     TINYINT NULL,
        postal_code             VARCHAR(32) NULL
    );
END;
GO

IF OBJECT_ID('dbo.transactions', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.transactions
    (
        t_dat               DATE NOT NULL,
        customer_id         VARCHAR(64) NOT NULL,
        article_id          VARCHAR(10) NOT NULL,
        price               DECIMAL(19, 8) NOT NULL,
        sales_channel_id    TINYINT NOT NULL
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.articles)
BEGIN
    BULK INSERT dbo.articles
    FROM '$(RAW_DATA_DIR)\articles.csv'
    WITH
    (
        FORMAT = 'CSV',
        FIRSTROW = 2,
        CODEPAGE = '65001',
        TABLOCK,
        BATCHSIZE = 100000
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.customers)
BEGIN
    BULK INSERT dbo.customers
    FROM '$(RAW_DATA_DIR)\customers.csv'
    WITH
    (
        FORMAT = 'CSV',
        FIRSTROW = 2,
        CODEPAGE = '65001',
        TABLOCK,
        BATCHSIZE = 100000
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.transactions)
BEGIN
    BULK INSERT dbo.transactions
    FROM '$(RAW_DATA_DIR)\transactions_train.csv'
    WITH
    (
        FORMAT = 'CSV',
        FIRSTROW = 2,
        CODEPAGE = '65001',
        TABLOCK,
        BATCHSIZE = 100000
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID('dbo.transactions')
      AND name = 'IX_transactions_t_dat_customer_id'
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_transactions_t_dat_customer_id
        ON dbo.transactions (t_dat, customer_id)
        INCLUDE (article_id, price, sales_channel_id);
END;
GO
