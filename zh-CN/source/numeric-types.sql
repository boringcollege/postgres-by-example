-- 整数类型
SELECT 1::smallint AS s, 1::integer AS i, 1000000::bigint AS b;

-- 没有显式指定类型的字面量会被解析成什么类型？
SELECT pg_typeof(1) AS literal_int_type;

-- 精确十进制数
SELECT 3.14::numeric(4, 2) AS pi, 12345.67::numeric(7, 2) AS money;

-- 不限定精度的 numeric 也能精确计算
SELECT '0.1'::numeric + '0.2'::numeric AS exact;

-- 浮点数表示近似值
SELECT 0.1::double precision + 0.2::double precision AS approximate;

-- 实用的序列生成函数
SELECT generate_series(1, 5) AS n;
