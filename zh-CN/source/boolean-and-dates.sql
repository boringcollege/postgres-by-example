-- 布尔值，真、假或 NULL
SELECT true AS t, false AS f, (1 = 1) AS same;

-- 布尔类型支持多种输入形式
SELECT 'yes'::boolean AS yes, 'n'::boolean AS n, '1'::boolean AS one;

-- 日期与时间
SELECT current_date AS today,
       current_timestamp AS now_tz,
       localtimestamp AS now_local,
       current_time AS time_now;

-- 转换日期和时间字面量的类型
SELECT '2024-01-15'::date AS d,
       '2024-01-15 10:30:00'::timestamp AS ts,
       '2024-01-15 10:30:00+00'::timestamptz AS ts_tz;

-- 使用 interval 做时间运算
SELECT current_date + 7 AS in_a_week,
       current_timestamp - interval '1 hour' AS an_hour_ago,
       date '2024-12-31' - date '2024-01-01' AS days_between;

-- 提取日期的各个部分
SELECT extract(year FROM current_date) AS year,
       extract(dow  FROM current_date) AS day_of_week;
