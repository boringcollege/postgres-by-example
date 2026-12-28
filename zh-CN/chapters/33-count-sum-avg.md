# PostgreSQL 实例教程：计数、求和与平均值

**聚合函数**把多行数据汇总为一个值。最常用的五个是 `count`、`sum`、`avg`、`min` 和 `max`。它们处理 NULL 的方式略有不同。`count(*)` 统计所有行，包括含 NULL 的行。`count(col)` 只统计 `col` 中非 NULL 的值。`sum`、`avg`、`min` 和 `max` 都会忽略 NULL。还有几十个函数也按这种方式汇总多行，例如 `stddev`、`string_agg`、`array_agg`、`bool_and`、`bool_or` 和 `jsonb_agg`。

**本章要点**
- 区分 `count(*)`、`count(col)` 和 `count(DISTINCT col)`
- 对数值等类型使用 `sum`、`avg`、`min` 和 `max`
- 聚合函数如何处理 NULL
- 用 `string_agg` 和 `array_agg` 构建列表
- 用 `FILTER (WHERE ...)` 为各个聚合函数分别设置筛选条件

```sql
-- 基本计数
SELECT count(*) AS total_rows FROM fruits;
SELECT count(name) AS non_null_names FROM fruits;
SELECT count(DISTINCT name) AS unique_names FROM fruits;

-- 求和与求平均值
SELECT sum(id) AS sum_id, avg(id) AS avg_id, round(avg(id), 2) AS avg_round
FROM fruits;

-- 最小值和最大值适用于数字、文本和日期
SELECT min(name) AS min_name, max(name) AS max_name FROM fruits;

-- 将一列值合并成字符串或数组
SELECT string_agg(name, ', ' ORDER BY id) AS names_csv,
       array_agg(name ORDER BY id)         AS names_arr
FROM fruits;

-- 用 FILTER 为各个聚合函数分别指定 WHERE 条件，省去繁琐的 CASE WHEN
SELECT count(*) AS total,
       count(*) FILTER (WHERE id <= 3) AS low,
       count(*) FILTER (WHERE id > 3)  AS high,
       sum(id)  FILTER (WHERE id > 3)  AS high_sum
FROM fruits;
```

`count(*)` 直接统计行数，快捷清晰。想知道“有多少行的 `email` 非 NULL”时，用 `count(col)`，它会跳过 `col` 中的 NULL。`count(DISTINCT col)` 要先得到去重后的值集合，因此通常更慢。

`sum` 返回总和。没有输入行时，按 SQL 标准返回 NULL，结果并非 0。`avg` 在没有输入行时也返回 NULL。整数的平均值未必是整数，因此对整数求平均会返回 `numeric`。`min` 和 `max` 适用于所有可排序类型，包括文本和时间戳。

需要展示列表时，可以用 PostgreSQL 的 `string_agg` 和 `array_agg` 把多个值拼成字符串或收集到数组中。函数内部可加 `ORDER BY` 指定排列顺序，默认顺序没有保证。

按 SQL 标准，可以用 `FILTER (WHERE ...)` 单独限定某个聚合函数处理哪些行。它能替代过去常用的 `sum(CASE WHEN cond THEN x END)`，结果相同，写法更清楚。

运行示例：

```bash
$ psql -f source/count-sum-avg.sql postgres
 total_rows
------------
          8
(1 row)
 ...
   names_csv
-----------------------------------------------------------
 apricot, blueberry, chestnut, damson, elderberry, fruit_1, fruit_2, fruit_3
(1 row)

 total | low | high | high_sum
-------+-----+------+----------
     8 |   3 |    5 |      315
(1 row)
```

**常见误区**
- 没有输入行时，`sum` 返回 `NULL`。如果需要 `0`，请写 `COALESCE(sum(x), 0)`。
- 对整数列调用 `avg` 会得到 `numeric` 类型的结果。要四舍五入后显示，可以在外层加 `round`。
- `count(col)` 会主动跳过 NULL，初学者容易忽略这一点。统计行数用 `count(*)`，统计表达式的非空值个数用 `count(表达式)`。
- 不带 `GROUP BY` 时，聚合会把整个结果汇总成一行。加上 `GROUP BY` 后，每组得到一行，下一章会介绍。

**提示** 把聚合函数和 `FILTER` 搭配起来，一次扫描就能算出多项统计值。例如 `SELECT count(*), count(*) FILTER (WHERE is_active), avg(amount) FILTER (WHERE status = 'paid'), max(created_at) FROM ...`。

**动手练习** 运行 `ALTER TABLE fruits ADD COLUMN price numeric(10,2);` 给 `fruits` 加一列价格，再用 `UPDATE` 填入部分价格，对该列分别调用 `sum`、`avg`、`min` 和 `max`。然后试试 `SELECT string_agg(name, ', ' ORDER BY id DESC) FROM fruits;`，观察名称如何按编号倒序排列。

示例脚本 [count-sum-avg.sql](../source/count-sum-avg.sql)

下一章 [用 GROUP BY 分组](34-group-by.md)

[返回目录](../README.md)
