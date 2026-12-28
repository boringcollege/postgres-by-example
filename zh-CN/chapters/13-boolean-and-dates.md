# PostgreSQL 实例教程：布尔值与日期时间

PostgreSQL 的 `boolean` 列可以保存 `true`、`false` 或 `NULL`。日期和时间则有几种常用类型。`date` 表示某一天，`time` 表示一天中的某个时刻，`timestamp` 表示不含时区的日期和时间，`timestamptz`（`timestamp with time zone`）则会根据时区偏移量确定具体的时间点。应用中记录事件发生的时间，通常应选 `timestamptz`。

**本章要点**
- 了解 `boolean` 类型支持的多种输入形式（`true`、`'t'`、`'yes'`、`'1'`）
- 区分四种核心日期时间类型及其适用场景
- 理解为什么通常优先使用 `timestamptz` 而非 `timestamp`
- 使用 `current_date`、`current_timestamp`、`now()` 和 `localtime`
- 用 `interval` 做日期运算

```sql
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
```

布尔类型接受多种输入字符串，包括 `true`、`false`、`t`、`f`、`yes`、`no`、`y`、`n`、`1`、`0`、`on`、`off`。在 psql 中，真和假分别显示为 `t` 和 `f`。比较运算（如 `=`、`<>`）会产生布尔结果，可以把这个结果存进布尔列。

`timestamp without time zone`（简写为 `timestamp`）记录的是钟表上显示的日期和时间，没有地理位置或时区信息。写入 `2024-01-15 10:00:00` 后，无论谁来读取，得到的都是这个值。`timestamp with time zone`（`timestamptz`）在内部以 UTC 表示时间点，显示时转换为当前会话的时区。两个时区不同的会话读取同一个 `timestamptz`，看到的当地时间可能不同，所指的**时间点**却相同。

要回答“这件事发生在什么时候”，例如订单何时提交、日志何时写入、用户何时创建，几乎都应该选 `timestamptz`。普通 `timestamp` 适用于只关心当地钟表时间的少数场景，例如食谱要求在指定日期的当地上午 10 点开始烘焙，无论用户身处哪个时区。

运行示例：

```bash
$ psql -f source/boolean-and-dates.sql postgres
 t | f | same
---+---+------
 t | f | t
(1 row)
 ...
   today
------------
 2024-xx-xx
(1 row)
 ...
```

**常见误区**
- 用 `timestamp` 存储事件时间，一年后可能无法确定它记录的是 UTC、服务器当地时间还是用户当地时间。记录事件时间应使用 `timestamptz`。
- 比较 `date` 和 `timestamp` 时，PostgreSQL 会自动做类型转换。如果涉及带时区的时间戳，结果还可能受会话时区影响。对时区敏感的查询应显式指定时区。
- `now()` 返回的是**事务开始时**的时间。在长事务内反复调用它，结果都一样。需要调用那一刻的实际时间时，使用 `clock_timestamp()`。
- 给日期加上 `interval '1 month'`，会得到下个月的日期，但遇到月末时结果可能出乎意料。例如 1 月 31 日加一个月会得到 2 月 28 日或 29 日。

**提示** 可以用 `SET TIME ZONE 'UTC';` 设置当前会话的时区。生产环境中可以让数据库使用 UTC，在应用层向用户展示时间时再转换时区。

**动手练习** 运行 `SELECT current_timestamp, now(), clock_timestamp();`。单独运行这条语句时，前两项相同，第三项通常非常接近。然后运行 `BEGIN; SELECT now(); SELECT pg_sleep(1); SELECT now(); COMMIT;`，看看等待一秒后两次查询的结果如何。

示例脚本 [boolean-and-dates.sql](../source/boolean-and-dates.sql)

下一章 [UUID 与 JSONB](14-uuid-jsonb.md)

[返回目录](../README.md)
