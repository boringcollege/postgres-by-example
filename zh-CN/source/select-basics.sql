-- 字面量和表达式无需 FROM
SELECT 1 AS one;
SELECT 2 + 3 AS sum, 10 / 4 AS quotient, 10 / 4.0 AS real_quotient;
SELECT 'hello' AS greeting, length('hello') AS chars;

-- 一行中返回多列
SELECT 1 AS a, 2 AS b, 'x' AS c;

-- 从表中读取数据（这里用的是系统目录）
SELECT relname, relkind
FROM pg_class
WHERE relname = 'pg_database'
LIMIT 1;
