-- 在 HAVING 中使用一个聚合条件
SELECT customer_id, count(*) AS order_count, sum(total) AS total_spent
FROM orders_example
GROUP BY customer_id
HAVING sum(total) > 30
ORDER BY customer_id;

-- 在 HAVING 中使用多个条件
SELECT customer_id, count(*) AS order_count, sum(total) AS total_spent
FROM orders_example
GROUP BY customer_id
HAVING count(*) >= 1 AND sum(total) > 30;

-- 先 WHERE 后 HAVING，先筛选行，再分组，最后筛选组
SELECT customer_id, count(*) AS order_count
FROM orders_example
WHERE total > 20
GROUP BY customer_id
HAVING count(*) >= 1;

-- 这里的 HAVING 不含聚合函数，语法正确，但用 WHERE 即可
SELECT customer_id
FROM orders_example
GROUP BY customer_id
HAVING customer_id > 50;
