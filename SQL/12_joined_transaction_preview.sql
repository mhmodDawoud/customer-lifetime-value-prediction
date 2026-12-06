SELECT TOP 100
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

INNER JOIN dbo.customers AS c
    ON t.customer_id = c.customer_id

INNER JOIN dbo.articles AS a
    ON t.article_id = a.article_id

ORDER BY t.t_dat;
GO