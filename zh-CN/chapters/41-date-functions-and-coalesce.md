# PostgreSQL 实例教程：日期函数与 COALESCE

PostgreSQL 支持丰富的日期和时间运算。`date_trunc` 把时间截断到指定精度，`extract` 提取单个字段，`interval` 用于加减一段时间。还有 `date_part`、`age`、`to_char` 和 `to_date` 可以处理其他需求。`COALESCE` 适用于多种类型，尤其适合在日期可能为 NULL 时提供默认值。

**本章要点**
- 用 `current_date`、`current_timestamp`、`now()` 和 `clock_timestamp()` 获取日期或时间
- 用 `date_trunc(unit, ts)` 截断到年、月、日或小时等精度
- 用 `extract(field FROM ts)` 提取年份、月份、星期几等字段
- `interval` 运算和格式化
- 用 `COALESCE` 为 NULL 提供备选值

```sql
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
       extract(dow       FROM current_date) AS day_of_week,  -- 0 表示星期日
       extract(isodow    FROM current_date) AS iso_dow,      -- 1 表示星期一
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
```

分析数据时，按月分组的常用写法是 `date_trunc('month', ts)`。它返回当月第一天零点的 `timestamp` 或 `timestamptz`。按周分组可以用 `date_trunc('week', ts)`，按自定义的固定时间间隔分组可以用 PostgreSQL 14 起提供的 `date_bin`。

`extract` 返回 `numeric`，较早版本返回 `double precision`。`dow` 用 0 表示星期日，`isodow` 遵循 ISO 8601，用 1 表示星期一。如果习惯把星期一当作一周的第一天，选 `isodow` 就很方便。

`age(end, start)` 把时间差表示成年、月、日等单位，适合显示成“3 年 2 个月”。要计算实际经过的时间，可以把两个 `timestamptz` 值相减，得到以天、小时、秒等单位表示的时间间隔。

`COALESCE` 从左向右检查参数，返回第一个非 NULL 值。它常用来提供默认值，例如 `COALESCE(user.display_name, user.email, 'Anonymous')`。

运行示例：

```bash
$ psql -f source/date-functions-and-coalesce.sql postgres
    today    |          now_tz             |       wall_clock
-------------+-----------------------------+-----------------------------
 2026-xx-xx  | 2026-xx-xx xx:xx:xx.xxxxxx+00 | 2026-xx-xx xx:xx:xx.xxxxxx+00
(1 row)
 ...
```

**常见误区**
- `now()` 返回**事务开始时**的时间。在长事务中，每次调用的结果都一样。要读取调用当时的实际时间，用 `clock_timestamp()`。
- 混用 `timestamp` 和 `timestamptz` 时，PostgreSQL 会隐式采用会话时区。转换或显示时，可以用 `at time zone 'UTC'` 明确指定时区。存储具体时刻时尽量使用 `timestamptz`。
- `date_trunc` 截断时间戳后仍保留其类型。例如 `date_trunc('day', timestamptz)` 返回 `timestamptz`。如果只需要 `date`，还要做类型转换。
- 对带时区的时间戳用 `extract(epoch FROM ts)`，可以得到自 Unix 纪元起经过的秒数，方便与使用 Unix 时间的程序交换数据。
- `COALESCE` 会短路求值。找到非 NULL 的参数后，后面的表达式就不会再求值，其中的副作用也不会发生。

**提示** 下个月第一天可以写作 `date_trunc('month', current_date) + interval '1 month'`。本月最后一天只需再减一天，即 `date_trunc('month', current_date) + interval '1 month' - interval '1 day'`。报表查询中常用这两种写法。

**动手练习** 用 `date_trunc('year', current_date)` 算出今年第一天。用 `to_char(current_timestamp, 'YYYY-MM-DD"T"HH24:MI:SSOF')` 将时间戳格式化为 ISO 8601 形式。再写一条查询 `tasks_example` 的 `SELECT`，用 `COALESCE` 显示 `due_at` 的文本值，若为空则显示 `'no deadline'`。

示例脚本 [date-functions-and-coalesce.sql](../source/date-functions-and-coalesce.sql)

下一章 [CASE 条件表达式](42-case.md)

[返回目录](../README.md)
