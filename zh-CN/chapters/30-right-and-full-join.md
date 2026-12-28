# PostgreSQL 实例教程：右连接与全外连接

`RIGHT JOIN` 与 `LEFT JOIN` 方向相反。它保留右表的每一行，即使左表没有匹配项。`FULL OUTER JOIN` 则保留两侧的所有行，用 NULL 填充没有匹配项的那一侧。实际查询中，`LEFT JOIN` 远比 `RIGHT JOIN` 常见，因为先写主要的表，再用 `LEFT JOIN` 引入补充数据，读起来通常更自然。若想同时看到匹配项和两侧各自未匹配的行，例如制作对账报表，`FULL JOIN` 就很合适。

**本章要点**
- 用 `RIGHT JOIN` 保留右表的所有行
- 用 `FULL JOIN` 保留两张表的所有行
- 理解为什么 `LEFT JOIN` 通常更容易读懂
- 用 `WHERE other.id IS NULL` 找出没有匹配项的行
- 在两侧都可能出现 NULL 时安排排序

```sql
-- 使用上一章的 customers_example 和 orders_example
-- 如果还没建表，请先运行 inner-and-left-join.sql

-- 右连接（RIGHT JOIN）保留所有订单，即使找不到对应客户
SELECT c.name, o.id AS order_id, o.total
FROM customers_example c
RIGHT JOIN orders_example o ON o.customer_id = c.id
ORDER BY o.id;

-- 全外连接（FULL OUTER JOIN）保留所有客户和所有订单
SELECT c.name, o.id AS order_id, o.total
FROM customers_example c
FULL OUTER JOIN orders_example o ON o.customer_id = c.id
ORDER BY c.id NULLS LAST, o.id NULLS LAST;

-- 找出两侧各自没有匹配项的行
-- 没有订单的客户
SELECT c.id, c.name
FROM customers_example c
LEFT JOIN orders_example o ON o.customer_id = c.id
WHERE o.id IS NULL;

-- 找不到对应客户的订单
SELECT o.id, o.customer_id
FROM customers_example c
RIGHT JOIN orders_example o ON o.customer_id = c.id
WHERE c.id IS NULL;
```

把两张表的位置对调，右连接就可以改写成左连接。`A LEFT JOIN B ON cond` 与 `B RIGHT JOIN A ON cond` 的匹配结果相同。许多编码规范建议把 `RIGHT JOIN` 改写成 `LEFT JOIN`，让主要的表排在 `FROM` 子句的最前面。

`FULL OUTER JOIN` 对两侧一视同仁。两张表的每一行都会出现在结果中，没有匹配项的一侧用 NULL 填充。订单 3（`customer_id = 99`）的 `name` 为 NULL，Bob 和 Carol 的订单列也为 NULL。使用 `ORDER BY ... NULLS LAST` 可以让结果更易读。

要找出“A 中有、B 中没有匹配项的行”，经典的反连接写法是 `LEFT JOIN ... WHERE B.id IS NULL`。PostgreSQL 能识别这种写法，常常会生成高效的反连接执行计划。

运行示例前，请先创建上一章的两张表。

```bash
$ psql -f source/right-and-full-join.sql postgres
 name  | order_id | total
-------+----------+-------
 Alice |        1 | 50.00
 Alice |        2 | 30.00
       |        3 | 10.00
(3 rows)

 name  | order_id | total
-------+----------+-------
 Alice |        1 | 50.00
 Alice |        2 | 30.00
 Bob   |          |
 Carol |          |
       |        3 | 10.00
(5 rows)
 ...
```

**常见误区**
- 写了 `RIGHT JOIN`，读的时候却要在脑中把两张表左右对调。这时直接交换表的顺序，改用 `LEFT JOIN` 会更易读。
- `FULL JOIN` 的结果两侧都可能出现 NULL。用 `ORDER BY` 排序时，最好明确写出 `NULLS LAST` 或 `NULLS FIRST`，方便看出空值排在什么位置。
- 在 `LEFT JOIN` 后加 `WHERE other.id IS NULL` 是常用的反连接写法。也可以考虑 `NOT EXISTS (...)` 和 `NOT IN (...)`。如果可能有 NULL，通常用 `NOT EXISTS` 最稳妥。
- 很少需要用 `FULL JOIN` 连续连接多张表。多次一对多或多对多匹配可能让结果行数成倍增长，建议只在简单场景中使用。

**提示** 要找两个集合的对称差，也就是只属于其中一个集合的行，可以用 `FULL OUTER JOIN ... WHERE a.id IS NULL OR b.id IS NULL`。对比同一份数据在不同时点的两份快照时，这个写法很方便。

**动手练习** 给全外连接加上 `WHERE c.id IS NULL OR o.id IS NULL`，只显示未匹配的行。然后交换两张表的顺序，把前面的右连接改写成左连接，核对结果是否相同。

示例脚本 [right-and-full-join.sql](../source/right-and-full-join.sql)

下一章 [自连接](31-self-join.md)

[返回目录](../README.md)
