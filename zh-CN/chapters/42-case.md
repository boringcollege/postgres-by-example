# PostgreSQL 实例教程：CASE 条件表达式

`CASE` 是 SQL 中类似 `if/else` 的条件表达式，有两种形式。**搜索式 CASE**（`CASE WHEN cond THEN ... END`）可以判断任意布尔条件。**简单 CASE**（`CASE expr WHEN value THEN ... END`）把一个表达式的值与指定值逐一比较。凡是允许写表达式的地方都能用 `CASE`，包括 `SELECT`、`WHERE`、`ORDER BY`、`GROUP BY` 以及聚合函数内部的表达式。

**本章要点**
- 用搜索式 `CASE` 判断一般条件
- 用简单 `CASE` 判断值是否相等
- `ELSE` 的作用及省略它的后果
- 用 `CASE` 将行归类后分组
- 用 `CASE` 做条件聚合，以及何时可改用 `FILTER`

```sql
-- 搜索式 CASE，写法最灵活
SELECT id, name,
  CASE
    WHEN id <= 2  THEN 'low'
    WHEN id <= 4  THEN 'mid'
    ELSE              'high'
  END AS tier
FROM fruits
ORDER BY id
LIMIT 5;

-- 简单 CASE，判断是否相等
SELECT name,
  CASE name
    WHEN 'apricot' THEN 'A'
    WHEN 'blueberry' THEN 'B'
    ELSE '?'
  END AS code
FROM fruits
ORDER BY id
LIMIT 4;

-- 在 WHERE 中使用 CASE
SELECT id, name
FROM fruits
WHERE CASE WHEN id < 5 THEN id > 1 ELSE false END
ORDER BY id;

-- 用 CASE 把行归类，再统计各类的行数
SELECT
  CASE
    WHEN id <= 2 THEN 'low'
    WHEN id <= 4 THEN 'mid'
    ELSE              'high'
  END AS tier,
  count(*) AS cnt
FROM fruits
GROUP BY tier
ORDER BY tier;

-- 条件聚合，比较在函数内使用 CASE 和更简洁的 FILTER 写法
SELECT
  sum(CASE WHEN total > 30 THEN total ELSE 0 END) AS big_sum_old_style,
  sum(total) FILTER (WHERE total > 30)            AS big_sum_filter
FROM orders_example;
```

最常用的是**搜索式**。PostgreSQL 从上到下逐个判断条件，返回第一个成立的条件对应的结果。如果没有条件成立，又省略了 `ELSE`，结果就是 `NULL`。有时这正合需要，有时却会引发错误。

**简单形式**是相等判断的简写。`CASE name WHEN 'a' THEN ... END` 等价于 `CASE WHEN name = 'a' THEN ... END`。需要给许多离散值分别指定对应结果时，这种写法很简洁。

条件聚合只对满足条件的行计数或求和。过去常写 `sum(CASE WHEN cond THEN val ELSE 0 END)`，现在可以写成更清晰的 `sum(val) FILTER (WHERE cond)`。后者省去了逐行计算 `CASE` 的步骤，通常更快。适合时优先用 `FILTER`，但要注意，输入非空却没有行满足条件时，前者返回 0，后者返回 NULL。

运行示例：

```bash
$ psql -f source/case.sql postgres
 id |    name    | tier
----+------------+------
  1 | apricot    | low
  2 | blueberry  | low
  3 | chestnut   | mid
  4 | damson     | mid
  5 | elderberry | high
(5 rows)
 ...
```

**常见误区**
- 所有 `THEN` 和 `ELSE` 分支的结果都必须能转换成同一个类型。`CASE WHEN ... THEN 1 ELSE 'x' END` 会报错。混用类型时应显式转换，例如 `CASE WHEN ... THEN 1::text ELSE 'x' END`。
- 最常见的语法错误是漏写 `END`。
- 省略 `ELSE` 后，如果没有分支匹配，结果就是 `NULL`。需要其他默认值时，请明确写出 `ELSE ...`。
- `WHERE` 中可以写 `CASE`，但多数时候直接写布尔表达式更清楚。

**提示** `CASE` 和 `COALESCE` 的用途有重叠。要取第一个非 NULL 值，`COALESCE(a, b, c)` 更简洁。需要判断其他条件时，用 `CASE` 更合适。

**动手练习** 用 `CASE` 按 `id` 给每行打上 `'small'`、`'medium'` 或 `'large'` 标签，再按标签计数。在 `ORDER BY` 中用 `CASE` 自定义优先级的顺序，试试 `ORDER BY CASE priority WHEN 'high' THEN 1 WHEN 'mid' THEN 2 ELSE 3 END`。最后把 `sum(CASE WHEN ...)` 改写成 `sum(...) FILTER (WHERE ...)`。

示例脚本 [case.sql](../source/case.sql)

下一章 [用 CREATE INDEX 创建索引](43-create-index.md)

[返回目录](../README.md)
