# PostgreSQL 实例教程：用 GROUP BY 分组

`GROUP BY` 按一个或多个表达式的值把行分组，再对每组分别做聚合运算。不写 `GROUP BY` 时，聚合会把整个结果汇总为一行。加上它以后，每组各占一行，例如按客户用 `count` 统计订单数，按月用 `sum` 算总额，按类别用 `avg` 求平均值。`SELECT` 列表中未参与聚合的列必须出现在 `GROUP BY` 中，或在函数关系上依赖于分组列。

**本章要点**
- 按一列或多列分组
- 对每组分别做聚合运算
- 未参与聚合的列何时必须写进 `GROUP BY`
- 除了列名，还能用表达式分组
- 用 `GROUPING SETS`、`ROLLUP` 和 `CUBE` 做多层次汇总

```sql
-- 每位客户一行，列出订单数和总金额
SELECT customer_id,
       count(*)             AS order_count,
       sum(total)           AS total_spent,
       avg(total)::numeric(10,2) AS avg_order
FROM orders_example
GROUP BY customer_id
ORDER BY customer_id;

-- 按表达式分组（水果名称的首字母）
SELECT substring(name, 1, 1) AS letter, count(*) AS cnt
FROM fruits
GROUP BY substring(name, 1, 1)
ORDER BY letter;

-- 按多列分组
SELECT schemaname, count(*) AS table_count
FROM pg_tables
GROUP BY schemaname
ORDER BY table_count DESC
LIMIT 5;

-- 用 GROUPING SETS 在一次查询中完成多种分组
SELECT customer_id, count(*) AS orders, sum(total) AS spent
FROM orders_example
GROUP BY GROUPING SETS ((customer_id), ())   -- 按客户汇总，同时计算总计
ORDER BY customer_id NULLS LAST;

-- 用 ROLLUP 逐级计算小计
SELECT customer_id, sum(total) AS spent
FROM orders_example
GROUP BY ROLLUP (customer_id);
```

规则很简单。查询带有 `GROUP BY` 时，`SELECT` 列表中的列通常要么用于分组，要么放在聚合函数里。PostgreSQL 也能识别**函数依赖**。例如，`id` 是主键时，写了 `GROUP BY id` 就能直接引用 `name`，因为 `id` 唯一确定了 `name`。但不能写 `SELECT customer_id, total FROM orders GROUP BY customer_id;`，因为同一客户的多笔订单可能有不同的 `total`。

`GROUPING SETS` 及其简写形式 `ROLLUP` 和 `CUBE` 能在一次查询中生成多种分组，是联机分析处理（OLAP）报表的基础。`ROLLUP (a, b, c)` 生成 `(a, b, c)`、`(a, b)`、`(a)`、`()`，逐级汇总直到得出总计。`CUBE (a, b)` 则生成所有组合，即 `(a, b)`、`(a)`、`(b)`、`()`。

运行示例需要用到连接一章创建的 `orders_example` 表。

```bash
$ psql -f source/group-by.sql postgres
 customer_id | order_count | total_spent | avg_order
-------------+-------------+-------------+-----------
           1 |           2 |       80.00 |     40.00
          99 |           1 |       10.00 |     10.00
(2 rows)
 ...
```

**常见误区**
- 最常见的分组错误是 *“column 'x' must appear in the GROUP BY clause or be used in an aggregate function”*。可以按 `x` 分组，也可以将它放入 `min(x)`、`max(x)` 等聚合函数。
- 容易混淆的两步是 `WHERE` 和 `HAVING`。前者在分组**之前**筛选行，后者在分组**之后**筛选组，下一章会讲到。
- 按允许为空的列做 `GROUP BY` 时，所有 NULL 会归到同一组。不需要它们时，加上 `WHERE col IS NOT NULL`。
- 可以按表达式分组，例如 `GROUP BY date_trunc('month', created_at)`。不过，PostgreSQL 通常要为每行计算表达式。如果这条查询经常运行，可以考虑给表达式建索引。

**提示** `GROUP BY 1, 2` 表示按 `SELECT` 列表中的第一列和第二列分组。临时查询这样写很简洁，提交到代码库时最好写明列名，便于阅读。

**动手练习** 按水果名称的首字母给 `fruits` 分组，执行 `SELECT substring(name, 1, 1) AS letter, count(*) FROM fruits GROUP BY substring(name, 1, 1) ORDER BY letter;`。再试试 `GROUP BY 1`。最后加上下一章将讲到的 `HAVING count(*) > 1`，只看对应多种水果的首字母。

示例脚本 [group-by.sql](../source/group-by.sql)

下一章 [用 HAVING 筛选分组](35-having.md)

[返回目录](../README.md)
