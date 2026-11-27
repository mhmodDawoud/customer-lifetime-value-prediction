-- 1a. Transactions overview
SELECT COUNT(*) AS rows_n,
       MIN(t_dat) AS first_day,
       MAX(t_dat) AS last_day,
       SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)     AS null_customer,
       SUM(CASE WHEN article_id  IS NULL THEN 1 ELSE 0 END)     AS null_article,
       SUM(CASE WHEN t_dat       IS NULL THEN 1 ELSE 0 END)     AS null_date,
       SUM(CASE WHEN price IS NULL OR price <= 0 THEN 1 ELSE 0 END) AS bad_price
FROM dbo.transactions;

-- 1b. Customers: duplicates? (the two numbers should be equal)
SELECT COUNT(*) AS rows_n, COUNT(DISTINCT customer_id) AS distinct_customers FROM dbo.customers;

-- 1c. Categorical values and age range
SELECT club_member_status, COUNT(*) AS n FROM dbo.customers GROUP BY club_member_status;
SELECT fashion_news_frequency, COUNT(*) AS n FROM dbo.customers GROUP BY fashion_news_frequency;
SELECT MIN(age) AS min_age, MAX(age) AS max_age,
       SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) AS missing_age
FROM dbo.customers;