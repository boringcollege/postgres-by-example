-- 转换大小写和计算长度
SELECT upper('hello') AS u, lower('HELLO') AS l, length('hello') AS len;

-- 截取子串的 SQL 标准写法和函数调用写法
SELECT substring('postgresql' FROM 1 FOR 8) AS sql_form,
       substring('postgresql', 1, 8)        AS fn_form;

-- 查找位置，序号从 1 开始，找不到时返回 0
SELECT position('gre' IN 'postgresql') AS pos;

-- 去掉首尾字符和替换字符串
SELECT trim('  hi  ')                         AS trimmed,
       trim(both '/' FROM '/path/to/file/')   AS path_trim,
       replace('a-b-c', '-', '.')             AS replaced;

-- 拆分字符串
SELECT split_part('a.b.c.d', '.', 2)                  AS second_part,
       string_to_array('a,b,c', ',')                  AS as_array;

-- 拼接字符串时，concat 跳过 NULL，|| 遇到 NULL 则返回 NULL
SELECT 'a' || NULL AS pipe_null,
       concat('a', NULL, 'b') AS concat_null;

-- 正则匹配，~ 区分大小写，~* 忽略大小写
SELECT 'PostgreSQL' ~ 'gres' AS match,
       'PostgreSQL' ~* 'POSTGRE' AS imatch,
       regexp_replace('a1b2c3', '[0-9]', '#', 'g') AS no_digits;

-- 数值函数，包括 abs、round、ceil、floor、mod、power 和 random
SELECT abs(-5)                AS a,
       round(3.14159, 2)      AS r,
       ceil(2.1)              AS c,
       floor(2.9)             AS f,
       mod(10, 3)             AS m,
       power(2, 10)           AS p,
       round((random() * 100)::numeric, 2) AS rand;
