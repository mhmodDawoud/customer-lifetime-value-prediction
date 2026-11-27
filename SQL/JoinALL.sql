USE EcommerceDB;
GO

SELECT
    -- Transactions (all columns)
    t.*,

    -- Customers (all columns except customer_id)
    c.FN,
    c.Active,
    c.club_member_status,
    c.fashion_news_frequency,
    c.age,
    c.postal_code,

    -- Articles (all columns except article_id)
    a.product_code,
    a.prod_name,
    a.product_type_no,
    a.product_type_name,
    a.product_group_name,
    a.graphical_appearance_no,
    a.graphical_appearance_name,
    a.colour_group_code,
    a.colour_group_name,
    a.perceived_colour_value_id,
    a.perceived_colour_value_name,
    a.perceived_colour_master_id,
    a.perceived_colour_master_name,
    a.department_no,
    a.department_name,
    a.index_code,
    a.index_name,
    a.index_group_no,
    a.index_group_name,
    a.section_no,
    a.section_name,
    a.garment_group_no,
    a.garment_group_name,
    a.detail_desc

INTO dbo.transactions_full

FROM dbo.transactions AS t

INNER JOIN dbo.customers AS c
    ON t.customer_id = c.customer_id

INNER JOIN dbo.articles AS a
    ON t.article_id = a.article_id;
GO