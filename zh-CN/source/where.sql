-- 判断相等关系和大小关系
SELECT schemaname, tablename
FROM pg_tables
WHERE schemaname = 'pg_catalog'
ORDER BY tablename
LIMIT 3;

-- 模式匹配，% 匹配任意长度的字符串，_ 匹配单个字符
SELECT tablename
FROM pg_tables
WHERE tablename LIKE 'pg_a%'
ORDER BY tablename
LIMIT 5;

-- 忽略大小写的 ILIKE（PostgreSQL 扩展）
SELECT tablename FROM pg_tables WHERE tablename ILIKE 'PG_Class' LIMIT 1;

-- 组合多个条件
SELECT tablename
FROM pg_tables
WHERE schemaname = 'pg_catalog'
  AND tablename LIKE 'pg_%'
  AND tablename NOT LIKE 'pg_stat_%'
ORDER BY tablename
LIMIT 5;

-- 用 IN 判断值是否在列表中
SELECT tablename
FROM pg_tables
WHERE tablename IN ('pg_class', 'pg_database', 'pg_namespace')
ORDER BY tablename;

-- 用 BETWEEN 从生成的序列中筛选指定范围，包含两端
SELECT n FROM generate_series(1, 10) AS n WHERE n BETWEEN 3 AND 7;
