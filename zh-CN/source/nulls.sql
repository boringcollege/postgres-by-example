-- NULL 表示缺失或未知
SELECT 1 AS a, NULL AS b;

-- = NULL 的结果为 NULL，条件不成立，因此返回 0 行
SELECT * FROM (VALUES (1, NULL)) AS t(id, name) WHERE name = NULL;

-- 用 IS NULL 或 IS NOT NULL 正确判断空值
SELECT * FROM (VALUES (1, NULL)) AS t(id, name) WHERE name IS NULL;
SELECT * FROM (VALUES (1, 'x')) AS t(id, name) WHERE name IS NOT NULL;

-- 涉及 NULL 的算术运算结果为 NULL
SELECT 1 + NULL AS one_plus_null, 'a' || NULL AS concat_null;

-- COALESCE 返回第一个非空参数
SELECT COALESCE(NULL, NULL, 'default') AS coalesced;

-- NULLIF 在两个参数相等时返回 NULL，否则返回第一个参数
SELECT NULLIF(0, 0) AS hides_zero, NULLIF(5, 0) AS keeps_five;

-- 三值逻辑
SELECT (TRUE AND NULL) AS t_and_n, (TRUE OR NULL) AS t_or_n, (FALSE AND NULL) AS f_and_n;
