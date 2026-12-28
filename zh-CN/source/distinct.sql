-- 取一列中不重复的值
SELECT DISTINCT name FROM fruits ORDER BY name LIMIT 5;

-- 取多列中不重复的值组合
SELECT DISTINCT id, name FROM fruits ORDER BY id LIMIT 3;

-- DISTINCT ON 为表达式的每个不同取值保留一行
SELECT DISTINCT ON (substring(name, 1, 1)) substring(name, 1, 1) AS letter, id, name
FROM fruits
ORDER BY substring(name, 1, 1), id;

-- DISTINCT 将多个 NULL 视为同一个值
SELECT DISTINCT n FROM (VALUES (1), (NULL), (NULL), (2)) AS t(n) ORDER BY n;
