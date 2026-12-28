# PostgreSQL 实例教程：公用表表达式（WITH）

**公用表表达式**（CTE）是用 `WITH name AS (SELECT ...)` 定义的具名子查询。主查询和后续的 CTE 都能像引用表一样引用它。复杂的查询可以拆成几个 CTE，每个都有名字，各自完成一个任务，从上往下读就能看清整个过程。PostgreSQL 还支持**递归 CTE**（`WITH RECURSIVE`），让你只用 SQL 就能遍历树、图和链式结构。

**本章要点**
- 用 `WITH name AS (...)` 定义 CTE
- 在同一条查询中串联多个 CTE
- 在 `WITH` 中用 `INSERT`、`UPDATE` 和 `DELETE` 修改数据
- 用递归 CTE 遍历层级结构和图
- 比较 `MATERIALIZED` 和 `NOT MATERIALIZED` 对性能的影响

```sql
-- 单个 CTE
WITH spend AS (
  SELECT customer_id, sum(total) AS total_spent
  FROM orders_example
  GROUP BY customer_id
)
SELECT c.name, COALESCE(s.total_spent, 0) AS spent
FROM customers_example c
LEFT JOIN spend s ON s.customer_id = c.id
ORDER BY c.id;

-- 给多个 CTE 分别命名，方便阅读
WITH per_customer AS (
  SELECT customer_id, sum(total) AS total_spent, count(*) AS order_count
  FROM orders_example
  GROUP BY customer_id
),
big_spenders AS (
  SELECT * FROM per_customer WHERE total_spent > 30
)
SELECT c.name, b.total_spent, b.order_count
FROM big_spenders b
JOIN customers_example c ON c.id = b.customer_id
ORDER BY b.total_spent DESC;

-- 用 CTE 修改数据，归档订单并返回已归档的订单编号
DROP TABLE IF EXISTS orders_archive;
CREATE TABLE orders_archive (LIKE orders_example INCLUDING ALL);

WITH archived AS (
  DELETE FROM orders_example
  WHERE total < 20
  RETURNING *
)
INSERT INTO orders_archive
SELECT * FROM archived
RETURNING id;

-- 用递归 CTE 遍历员工层级
WITH RECURSIVE reports AS (
  -- 起始查询，找出没有经理的顶层员工
  SELECT id, name, manager_id, 1 AS depth
  FROM employees_example
  WHERE manager_id IS NULL
  UNION ALL
  -- 递归步骤，找出直属经理出现在上一层的员工
  SELECT e.id, e.name, e.manager_id, r.depth + 1
  FROM employees_example e
  JOIN reports r ON e.manager_id = r.id
)
SELECT depth, name FROM reports ORDER BY depth, id;
```

CTE 就是带名字的子查询。多个 CTE 之间用逗号分隔，后面的可以引用前面的。这样从上往下读，每一步都很清楚。与多层嵌套的派生表相比，CTE 通常更容易读懂和修改。

可修改数据的 CTE 是 PostgreSQL 的一大特色。把带 `RETURNING` 的 `INSERT`、`UPDATE` 或 `DELETE` 写在 CTE 中，后续操作就可以直接使用返回的行。整个过程只需一次网络往返，所有操作要么全部成功，要么全部撤销。上面把订单从一张表删除再插入另一张表的归档操作就是典型用法。

示例用 `UNION ALL` 连接递归 CTE 的两部分。**起始查询**产生最初的一批行，**递归查询**通过名称引用这个 CTE，继续生成更多行。PostgreSQL 会反复执行，直到没有新行为止。递归 CTE 适合查询层级关系（员工与经理）、遍历图（找出所有直接和间接依赖）以及生成数字或日期序列。

运行示例需要用到前面章节创建的表。

```bash
$ psql -f source/cte.sql postgres
 name  | spent
-------+-------
 Alice | 80.00
 Bob   |  0.00
 Carol |  0.00
(3 rows)
 ...
 depth | name
-------+-------
     1 | Alice
     2 | Bob
     2 | Carol
     3 | Dave
     3 | Eve
(5 rows)
```

**常见误区**
- 从 PostgreSQL 12 起，只引用一次、没有副作用的非递归查询 CTE 默认会内联，规划器可以像处理普通子查询一样优化它。如果希望像早期版本那样先把结果物化，可以写 `WITH x AS MATERIALIZED (...)`。
- 使用 `WITH RECURSIVE` 时，起始部分和递归部分通常用 `UNION ALL` 连接。确实需要去重时才用 `UNION`，因为每轮迭代都要额外检查重复行。
- 如果递归步骤一直产生新行，查询就可能陷入无限循环，耗尽可用资源。不能确定递归会自然结束时，加上 `WHERE depth < 100` 之类的终止条件。
- 同一 `WITH` 中的多个数据修改操作彼此之间以及它们与主语句之间的执行先后顺序都**没有保证**。不要依赖其他操作的副作用，需要传递数据时使用 `RETURNING` 的结果。

**提示** 查询超过约 20 行或包含两个以上的派生表时，拆成几个具名 CTE 往往更清楚。还可以暂时保留一个 CTE，把另一个内联，对比执行开销。

**动手练习** 写一个 CTE 算出订单平均金额，再在主查询中列出每笔订单及其金额与平均值的差。然后用递归 CTE 生成 1 到 10，试试 `WITH RECURSIVE t(n) AS (SELECT 1 UNION ALL SELECT n+1 FROM t WHERE n < 10) SELECT * FROM t;`。

示例脚本 [cte.sql](../source/cte.sql)

下一章 [窗口函数](39-window-functions.md)

[返回目录](../README.md)
