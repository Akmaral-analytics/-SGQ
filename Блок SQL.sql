select * from customers;
select * from     transactions;

#1 задание
SELECT 
    c.Id_client,
    c.Gender,
    c.Age,
    COUNT(t.Id_check) AS total_operations,
    SUM(t.Sum_payment) / COUNT(DISTINCT t.Id_check) AS avg_check,
    SUM(t.Sum_payment) / 12 AS avg_monthly_spend
FROM transactions t
JOIN customers c 
    ON t.Id_client = c.Id_client
WHERE t.date_new >= '2015-06-01'
  AND t.date_new < '2016-06-01'
GROUP BY c.Id_client, c.Gender, c.Age
HAVING COUNT(DISTINCT DATE_FORMAT(t.date_new, '%Y-%m')) = 12;
 
 #2 задание (а)
SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    SUM(Sum_payment) / COUNT(DISTINCT Id_check) AS avg_check
FROM transactions
WHERE date_new >= '2015-06-01'
  AND date_new < '2016-06-01'
GROUP BY month
ORDER BY month;
# 2 задание (b)
SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    COUNT(Id_check) AS total_operations
FROM transactions
WHERE date_new >= '2015-06-01'
  AND date_new < '2016-06-01'
GROUP BY month
ORDER BY month;

#2 задание (c)
SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    COUNT(DISTINCT Id_client) AS total_clients
FROM transactions
WHERE date_new >= '2015-06-01'
  AND date_new < '2016-06-01'
GROUP BY month
ORDER BY month;

#2 задание (d)

SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    COUNT(Id_check) AS operations,
    SUM(Sum_payment) AS total_sum,
    COUNT(Id_check) / (
        SELECT COUNT(*) FROM transactions
        WHERE date_new >= '2015-06-01'
          AND date_new < '2016-06-01'
    ) AS operations_share,
    SUM(Sum_payment) / (
        SELECT SUM(Sum_payment) FROM transactions
        WHERE date_new >= '2015-06-01'
          AND date_new < '2016-06-01'
    ) AS sum_share
FROM transactions
WHERE date_new >= '2015-06-01'
  AND date_new < '2016-06-01'
GROUP BY month
ORDER BY month;

#2 задание (e)
SELECT 
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    c.Gender,
    COUNT(t.Id_check) AS operations,
    COUNT(DISTINCT t.Id_client) AS clients,
    SUM(t.Sum_payment) AS total_sum
FROM transactions t
LEFT JOIN customers c 
    ON t.Id_client = c.Id_client
WHERE t.date_new >= '2015-06-01'
  AND t.date_new < '2016-06-01'
GROUP BY month, c.Gender
ORDER BY month, c.Gender;

# 3 задание
-- 3.1 Сумма и количество операций за весь период
SELECT 
    CASE 
        WHEN c.Age IS NULL THEN 'NA'
        WHEN c.Age < 10 THEN '0-9'
        WHEN c.Age < 20 THEN '10-19'
        WHEN c.Age < 30 THEN '20-29'
        WHEN c.Age < 40 THEN '30-39'
        WHEN c.Age < 50 THEN '40-49'
        WHEN c.Age < 60 THEN '50-59'
        WHEN c.Age < 70 THEN '60-69'
        ELSE '70+'
    END AS age_group,
    COUNT(t.Id_check) AS total_operations,
    SUM(t.Sum_payment) AS total_sum
FROM transactions t
LEFT JOIN customers c 
    ON t.Id_client = c.Id_client
WHERE t.date_new >= '2015-06-01'
  AND t.date_new < '2016-06-01'
GROUP BY age_group
ORDER BY age_group;
-- 3.2  по кварталам
SELECT 
    CONCAT(YEAR(t.date_new), '-Q', QUARTER(t.date_new)) AS quarter,
    CASE 
        WHEN c.Age IS NULL THEN 'NA'
        WHEN c.Age < 10 THEN '0-9'
        WHEN c.Age < 20 THEN '10-19'
        WHEN c.Age < 30 THEN '20-29'
        WHEN c.Age < 40 THEN '30-39'
        WHEN c.Age < 50 THEN '40-49'
        WHEN c.Age < 60 THEN '50-59'
        WHEN c.Age < 70 THEN '60-69'
        ELSE '70+'
    END AS age_group,
    COUNT(t.Id_check) AS operations,
    SUM(t.Sum_payment) AS total_sum,
    COUNT(DISTINCT t.Id_client) AS clients,
    -- средние показатели
    SUM(t.Sum_payment) / COUNT(DISTINCT t.Id_client) AS avg_sum_per_client,
    COUNT(t.Id_check) / COUNT(DISTINCT t.Id_client) AS avg_operations_per_client
FROM transactions t
LEFT JOIN customers c 
    ON t.Id_client = c.Id_client
WHERE t.date_new >= '2015-06-01'
  AND t.date_new < '2016-06-01'
GROUP BY quarter, age_group
ORDER BY quarter, age_group;
-- 3.3 Доли операций и суммы внутри квартала
SELECT 
    q.quarter,
    q.age_group,
    q.operations,
    q.total_sum,
    q.operations / total_q.operations AS operation_share,
    q.total_sum / total_q.total_sum AS sum_share

FROM (
    SELECT 
        CONCAT(YEAR(t.date_new), '-Q', QUARTER(t.date_new)) AS quarter,
        CASE 
            WHEN c.Age IS NULL THEN 'NA'
            WHEN c.Age < 10 THEN '0-9'
            WHEN c.Age < 20 THEN '10-19'
            WHEN c.Age < 30 THEN '20-29'
            WHEN c.Age < 40 THEN '30-39'
            WHEN c.Age < 50 THEN '40-49'
            WHEN c.Age < 60 THEN '50-59'
            WHEN c.Age < 70 THEN '60-69'
            ELSE '70+'
        END AS age_group,
        COUNT(t.Id_check) AS operations,
        SUM(t.Sum_payment) AS total_sum
    FROM transactions t
    LEFT JOIN customers c 
        ON t.Id_client = c.Id_client
    WHERE t.date_new >= '2015-06-01'
      AND t.date_new < '2016-06-01'
    GROUP BY quarter, age_group
) q
JOIN (
    SELECT 
        CONCAT(YEAR(date_new), '-Q', QUARTER(date_new)) AS quarter,
        COUNT(Id_check) AS operations,
        SUM(Sum_payment) AS total_sum
    FROM transactions
    WHERE date_new >= '2015-06-01'
      AND date_new < '2016-06-01'
    GROUP BY quarter
) total_q
ON q.quarter = total_q.quarter
ORDER BY q.quarter, q.age_group;