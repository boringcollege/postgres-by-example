-- 获取当前日期和时间
SELECT current_date AS today, current_timestamp AS now_tz, clock_timestamp() AS wall_clock;

-- 用 date_trunc 截断到指定精度
SELECT date_trunc('month', current_timestamp) AS month_start,
       date_trunc('day',   current_timestamp) AS day_start,
       date_trunc('hour',  current_timestamp) AS hour_start;

-- 时间间隔的加减运算
SELECT current_date + interval '7 days'    AS in_a_week,
       current_date - interval '1 month'   AS a_month_ago,
       current_timestamp + interval '90 minutes' AS in_90m;

-- 用时间间隔表示两个时间戳之差
SELECT age(timestamptz '2025-01-01', timestamptz '2024-03-15') AS gap;

-- 用 extract 提取字段
SELECT extract(year      FROM current_date) AS year,
       extract(month     FROM current_date) AS month,
       extract(dow       FROM current_date) AS day_of_week,
       extract(isodow    FROM current_date) AS iso_dow,
       extract(week      FROM current_date) AS iso_week;

-- 格式化与解析
SELECT to_char(current_timestamp, 'YYYY-MM-DD HH24:MI:SS TZ') AS formatted,
       to_date('2024-01-15', 'YYYY-MM-DD')                    AS parsed;

-- 用 COALESCE 取第一个非 NULL 的值
SELECT COALESCE(NULL, NULL, 'default') AS c1,
       COALESCE(NULL, 42)              AS c2,
       COALESCE(due_at, current_timestamp + interval '7 days') AS due_or_default
FROM tasks_example
ORDER BY id;
