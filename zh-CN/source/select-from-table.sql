-- 返回所有列，顺序与 CREATE TABLE 的定义一致
SELECT * FROM fruits ORDER BY id;

-- 按列出的顺序返回指定的列
SELECT name, id FROM fruits ORDER BY id;

-- 为输出列起别名
SELECT id AS fruit_id, name AS fruit_name FROM fruits ORDER BY id LIMIT 3;

-- 同时筛选和排序
SELECT id, name
FROM fruits
WHERE id BETWEEN 2 AND 4
ORDER BY name;

-- 统计行数
SELECT count(*) AS total FROM fruits;
