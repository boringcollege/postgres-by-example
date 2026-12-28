-- 在 WHERE 中使用标量子查询
SELECT id, name
FROM fruits
WHERE id = (SELECT max(id) FROM fruits);

-- 在 SELECT 列表中使用标量子查询
SELECT name, id, (SELECT count(*) FROM fruits) AS total_fruits
FROM fruits
ORDER BY id
LIMIT 3;

-- 用 IN 判断一个值是否在集合中
SELECT *
FROM fruits
WHERE id IN (SELECT id FROM fruits WHERE id <= 2)
ORDER BY id;

-- 没有 NULL 时可以放心使用 NOT IN
SELECT id, name
FROM fruits
WHERE id NOT IN (SELECT id FROM fruits WHERE id > 100)
ORDER BY id;

-- 用 ANY 和 ALL 将比较运算应用到子查询返回的集合上
SELECT id, name
FROM fruits
WHERE id > ALL (SELECT id FROM fruits WHERE id < 4)
ORDER BY id;

-- 相关子查询会引用外层行（这里是 c.id）
SELECT c.id, c.name,
       (SELECT count(*) FROM orders_example o WHERE o.customer_id = c.id) AS order_count
FROM customers_example c
ORDER BY c.id;
