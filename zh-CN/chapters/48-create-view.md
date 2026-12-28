# PostgreSQL 实例教程：用 CREATE VIEW 创建视图

视图是一条保存下来并取了名字的 `SELECT` 查询。你可以像查表一样查视图，每次查询时才计算结果，普通视图本身不存储数据行。可以把复杂的连接藏在简短的视图名后面，也可以只授予用户对视图的 `SELECT` 权限，限制他们能看到的列。即使底层表结构不断变化，视图也能为应用提供稳定的接口。下一章将介绍会保存查询结果的物化视图。

**本章要点**
- 用 `CREATE OR REPLACE VIEW` 创建或替换视图
- 判断视图是否可更新
- 用 `WITH CHECK OPTION` 确保修改后的行仍符合视图条件
- 只授予视图访问权，保护底层表
- 列出和删除视图

```sql
-- 简单视图，列出客户和订单数
CREATE OR REPLACE VIEW customer_orders AS
SELECT c.id, c.name, count(o.id) AS order_count, COALESCE(sum(o.total), 0) AS total_spent
FROM customers_example c
LEFT JOIN orders_example o ON o.customer_id = c.id
GROUP BY c.id, c.name;

-- 像查询表一样使用视图
SELECT * FROM customer_orders WHERE total_spent > 0 ORDER BY total_spent DESC;

-- 简单的可更新视图，没有连接、聚合或 DISTINCT
CREATE OR REPLACE VIEW alice_orders AS
SELECT * FROM orders_example WHERE customer_id = 1;

-- 通过可更新视图插入数据
INSERT INTO alice_orders (id, customer_id, total) VALUES (10, 1, 99.00);

-- WITH CHECK OPTION 拒绝不满足视图 WHERE 条件的插入或更新
CREATE OR REPLACE VIEW alice_orders_strict AS
SELECT * FROM orders_example WHERE customer_id = 1
WITH CHECK OPTION;

-- customer_id = 2 不在视图范围内，因此下面这条语句会失败
-- INSERT INTO alice_orders_strict (id, customer_id, total) VALUES (11, 2, 1.00);

-- 列出视图
SELECT viewname, definition
FROM pg_views
WHERE schemaname = 'public'
ORDER BY viewname;

-- 删除视图
DROP VIEW IF EXISTS alice_orders;
DROP VIEW IF EXISTS alice_orders_strict;
DROP VIEW IF EXISTS customer_orders;
```

普通视图是虚拟的。每次对它执行 `SELECT`，都要重新计算底层查询。规划器通常可以像展开宏一样展开视图，视图本身不会缓存结果。因此结果不会因缓存而过时，也不会因为用了视图就自动提速。视图的价值在于封装查询细节。

如果视图能直接映射到单张底层表，且没有聚合、连接、`DISTINCT` 或集合运算等，通常就能通过它执行 `INSERT`、`UPDATE` 和 `DELETE`。更改会写到底层表。`WITH CHECK OPTION` 能阻止 `UPDATE` 把行改到视图的筛选范围之外。

视图已存在时，`CREATE OR REPLACE VIEW` 会更新定义。原有列的名称、顺序和类型必须保持兼容。删除列通常需要重建视图，改名可用 `ALTER VIEW ... RENAME COLUMN`。

先准备好 `customers_example` 和 `orders_example` 两张表，再运行脚本。

```bash
$ psql -f source/create-view.sql postgres
CREATE VIEW
 id | name  | order_count | total_spent
----+-------+-------------+-------------
  1 | Alice |           2 |       80.00
(1 row)
 ...
```

**常见误区**
- 查询视图时仍要执行底层查询。若要反复计算开销很大的结果，可以考虑物化视图。
- 自动可更新的条件很严格。聚合、`DISTINCT`、`GROUP BY`、集合运算或多张基表通常都会使视图无法自动更新。高级用法是编写 `INSTEAD OF` 触发器处理写入。
- `CREATE OR REPLACE VIEW` 不能直接修改已有列的名称或类型。如果要重建视图，先检查依赖它的其他对象。
- 一行查询背后可能藏着耗时数秒的连接。用 `EXPLAIN` 查看执行计划。

**提示** 视图很适合限制应用能读到的数据。创建一个只返回所需列的视图，例如排除 `password_hash`，然后只授予应用角色对视图的 `SELECT` 权限，保留对底层表的访问限制。

**动手练习** 创建一个列出从未下单客户的视图，试试 `HAVING count(o.id) = 0`。在脚本末尾删除视图之前，在 psql 中用 `\d customer_orders` 查看定义。再创建一个只包含某位客户订单的可更新视图，通过它执行 `UPDATE`，观察底层表的变化。

示例脚本 [create-view.sql](../source/create-view.sql)

下一章 [物化视图](49-materialized-views.md)

[返回目录](../README.md)
