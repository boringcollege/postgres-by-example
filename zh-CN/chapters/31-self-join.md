# PostgreSQL 实例教程：自连接

把一张表和它自身连接起来，就叫作**自连接**。给表取两个别名，PostgreSQL 就能区分两次引用，再用连接条件把相关的行配对。员工与经理、评论与上级评论、前驱与后继，都是同类记录之间的关系，适合用自连接查询。只查一层时，自连接简单又快。层数不确定时，可以用后面会讲到的递归 CTE。

**本章要点**
- 用两个别名把表连接到自身
- 在自连接中选择 `INNER` 或 `LEFT`
- 表示一层上下级关系（员工 → 直属经理）
- 初识递归 CTE，查询任意层级
- 给列取清晰的名字

```sql
DROP TABLE IF EXISTS employees_example;
CREATE TABLE employees_example (
  id         integer PRIMARY KEY,
  name       text NOT NULL,
  manager_id integer REFERENCES employees_example(id)
);

INSERT INTO employees_example VALUES
  (1, 'Alice',  NULL),    -- 位于组织结构的顶层
  (2, 'Bob',    1),       -- 向 Alice 汇报
  (3, 'Carol',  1),       -- 向 Alice 汇报
  (4, 'Dave',   2),       -- 向 Bob 汇报
  (5, 'Eve',    2);       -- 向 Bob 汇报

-- 只查一层，列出员工及其直属经理
SELECT e.name AS employee, m.name AS manager
FROM employees_example e
LEFT JOIN employees_example m ON e.manager_id = m.id
ORDER BY e.id;

-- 统计每位经理的直属下属人数
SELECT m.name AS manager, count(e.id) AS direct_reports
FROM employees_example m
LEFT JOIN employees_example e ON e.manager_id = m.id
GROUP BY m.id, m.name
ORDER BY m.id;

-- 初试递归，向上查到最高层（详见公用表表达式一章）
WITH RECURSIVE chain AS (
  SELECT id, name, manager_id, 1 AS depth
  FROM employees_example
  WHERE id = 4                                       -- 从 Dave 开始
  UNION ALL
  SELECT e.id, e.name, e.manager_id, c.depth + 1
  FROM employees_example e
  JOIN chain c ON e.id = c.manager_id
)
SELECT * FROM chain;
```

在 `FROM employees_example e LEFT JOIN employees_example m ON e.manager_id = m.id` 中，`e` 代表**员工**所在的行，`m` 代表**经理**所在的行。两个别名指向同一张物理表，PostgreSQL 会分别处理这两次引用。使用 `LEFT JOIN` 就能保留没有上级的员工（Alice），其经理列为 NULL。

第二条查询采用了常见写法 `count(e.id)`。如果写成 `count(*)`，没有匹配项时补上 NULL 的那一行也会算进去，连没有下属的人都会显示有一名下属。`count(e.id)` 只统计非 NULL 的员工编号，得到的就是实际下属人数。

最后的递归 CTE 让你提前体验[公用表表达式](38-cte.md)。用 `WITH RECURSIVE` 可以逐层向上查找，层数不限。先以 Dave 这一行为起点，再在每轮递归中与 `chain` 连接，往上走一层。

运行示例：

```bash
$ psql -f source/self-join.sql postgres
DROP TABLE
CREATE TABLE
INSERT 0 5
 employee | manager
----------+---------
 Alice    |
 Bob      | Alice
 Carol    | Alice
 Dave     | Bob
 Eve      | Bob
(5 rows)
 ...
```

**常见误区**
- 误用 `INNER JOIN` 会悄悄丢掉最顶层的行。顶层员工没有经理，只有用 `LEFT JOIN` 才能在这里保留该行。
- 别忘了 `e` 和 `m` 指向同一张表。如果连接条件允许一行匹配到自身，可以加 `WHERE e.id <> m.id` 排除这种情况。
- 要找出没有子项的分组，应统计连接表中的编号，写成 `count(child.id)`。用 `count(*)` 会把补空的行也算进去。
- 层级深度不固定时，很难靠反复自连接（员工 → 经理 → 经理的经理 → …）解决问题。此时用 `WITH RECURSIVE`。

**提示** 朋友关系这类对称关系通常用单独的关联表表示。对于经理与下属、父项与子项这类非对称关系，用一列引用本表就很合适。

**动手练习** 添加第六名员工，让他向 Carol 汇报。重新统计直属下属人数，Carol 现在应该有一名下属。再把递归 CTE 的起点从 Dave 改为 Eve，观察汇报路径的变化。

示例脚本 [self-join.sql](../source/self-join.sql)

下一章 [集合运算（UNION、INTERSECT、EXCEPT）](32-union-intersect-except.md)

[返回目录](../README.md)
