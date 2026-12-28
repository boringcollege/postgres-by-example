# PostgreSQL 实例教程：EXISTS 与派生表

只要子查询返回至少一行，`EXISTS (subquery)` 就为真。要判断“有没有符合条件的关联记录”，最常用的就是 `EXISTS`，通常搭配引用外层行的**相关子查询**。把子查询放进 `FROM` 子句，给它起个别名，就可以像使用一张表那样使用它，这就是**派生表**。在学习 CTE 和窗口函数之前，这两种用法已经能应付大多数查询。

**本章要点**
- 用 `EXISTS` 和 `NOT EXISTS` 判断是否存在符合条件的行
- 子查询可能返回 NULL 时，为什么优先用 `NOT EXISTS` 而非 `NOT IN`
- 在 `FROM` 中给子查询取别名，构成派生表
- 派生表何时比 CTE 更清楚
- 这些写法与 `IN` 和连接的关系

```sql
-- 用 EXISTS 找出至少下过一笔订单的客户
SELECT c.id, c.name
FROM customers_example c
WHERE EXISTS (
  SELECT 1 FROM orders_example o WHERE o.customer_id = c.id
)
ORDER BY c.id;

-- 用 NOT EXISTS 找出没有订单的客户（即使 customer_id 含 NULL 也适用）
SELECT c.id, c.name
FROM customers_example c
WHERE NOT EXISTS (
  SELECT 1 FROM orders_example o WHERE o.customer_id = c.id
)
ORDER BY c.id;

-- 在 FROM 中使用子查询并取别名，构成派生表
SELECT sub.customer_id, sub.total_spent
FROM (
  SELECT customer_id, sum(total) AS total_spent
  FROM orders_example
  GROUP BY customer_id
) AS sub
WHERE sub.total_spent > 30
ORDER BY sub.customer_id;

-- 把派生表与原表连接
SELECT c.name, latest.total
FROM customers_example c
JOIN (
  SELECT customer_id, max(total) AS total
  FROM orders_example
  GROUP BY customer_id
) AS latest ON latest.customer_id = c.id
ORDER BY c.id;
```

`EXISTS` 里的 `SELECT 1` 只是约定俗成的写法。PostgreSQL 只关心子查询能否返回行，不关心具体返回哪些列。这里写 `SELECT 1`、`SELECT *` 或 `SELECT NULL` 效果相同。大家习惯写 `SELECT 1`，表达“无需读取具体列”的意思。

**派生表**也叫**内联视图**，就是 `FROM` 中的子查询。右括号后的别名给结果起了个名字，方便其他地方引用。派生表可以灵活组合，既能连接、筛选和分组，也能嵌套。主要缺点是复杂的派生表容易把关键逻辑埋在查询中间。需要给中间结果命名时，下一章介绍的 CTE 通常更清晰。

运行示例需要用到 `customers_example` 和 `orders_example` 表。

```bash
$ psql -f source/exists-and-derived-tables.sql postgres
 id | name
----+------
  1 | Alice
(1 row)

 id | name
----+------
  2 | Bob
  3 | Carol
(2 rows)
 ...
```

**常见误区**
- 用作筛选条件时，`IN (SELECT col FROM t)` 和 `EXISTS (SELECT 1 FROM t WHERE t.col = outer.col)` 通常选出相同的行。但如果可能出现 NULL，`NOT IN` 和 `NOT EXISTS` 的结果就可能不同。此时优先用 `NOT EXISTS`。
- 建议始终给派生表取别名，例如 `SELECT * FROM (...) AS x`。PostgreSQL 16 之前的版本要求提供别名，漏写是常见的语法错误。
- 派生表内部可以写 `ORDER BY`，但外层查询使用它时不保证保留原有顺序。要保证最终顺序，请在最外层排序。
- 一些旧教程声称 `EXISTS` 总比 `IN` 慢。现代 PostgreSQL 的规划器能很好地处理两种写法，选择时优先考虑正确性和可读性。

**提示** `EXISTS` 可以短路求值，找到第一条匹配记录就能停止。因此，即使表很大，只要很快就能找到匹配行，`WHERE EXISTS (SELECT 1 FROM big_table WHERE ...)` 也可能非常快。

**动手练习** 找出名称只出现一次的水果，执行 `SELECT name FROM fruits f WHERE NOT EXISTS (SELECT 1 FROM fruits f2 WHERE f2.name = f.name AND f2.id <> f.id);`。然后试着在脑中把派生表改写成 CTE，提前体验下一章的写法。可以对照 `WITH spend AS (SELECT customer_id, sum(total) AS total_spent FROM orders_example GROUP BY customer_id) SELECT * FROM spend WHERE total_spent > 30;`。

示例脚本 [exists-and-derived-tables.sql](../source/exists-and-derived-tables.sql)

下一章 [公用表表达式（WITH）](38-cte.md)

[返回目录](../README.md)
