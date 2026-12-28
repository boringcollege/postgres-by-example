# PostgreSQL 实例教程：标量子查询与 IN 子查询

**子查询**就是写在另一条查询里的 `SELECT`，常见的有三种。**标量子查询**通常返回一行一列，可以放在允许使用单个值的地方。**IN 子查询**判断一个值是否属于某个集合，写作 `WHERE col IN (subquery)`。**EXISTS 子查询**判断子查询有没有返回行，下一章会介绍。引用外层行的叫**相关子查询**，独立运行的叫**非相关子查询**。PostgreSQL 很擅长优化这类查询，可以放心使用。

**本章要点**
- 标量子查询如何返回一行一列
- 用 `IN (subquery)` 判断一个值是否在集合中
- `NOT IN` 遇到 NULL 时的陷阱
- 用 `ANY` 和 `ALL` 把更多比较运算应用到集合上
- 何时用子查询，何时用连接

```sql
-- 标量子查询，找出编号最大的水果
SELECT id, name
FROM fruits
WHERE id = (SELECT max(id) FROM fruits);

-- 在 SELECT 列表中使用标量子查询
SELECT name,
       id,
       (SELECT count(*) FROM fruits) AS total_fruits
FROM fruits
ORDER BY id
LIMIT 3;

-- 用 IN 判断一个值是否在集合中
SELECT *
FROM fruits
WHERE id IN (SELECT id FROM fruits WHERE id <= 2)
ORDER BY id;

-- 没有 NULL 时可以放心使用 NOT IN
SELECT id, name
FROM fruits
WHERE id NOT IN (SELECT id FROM fruits WHERE id > 100)
ORDER BY id;

-- 用 ANY 和 ALL 将比较运算应用到子查询返回的集合上
SELECT id, name
FROM fruits
WHERE id > ALL (SELECT id FROM fruits WHERE id < 4)
ORDER BY id;

-- 相关子查询会引用外层行（这里是 c.id）
SELECT c.id, c.name,
       (SELECT count(*) FROM orders_example o WHERE o.customer_id = c.id) AS order_count
FROM customers_example c
ORDER BY c.id;
```

标量子查询只能返回一列，且**最多一行**。没有返回行时按 NULL 处理，超过一行就会报错。需要从表本身求出一个值（如最大值、记录数或最新值）时，这种写法特别方便。

`IN (subquery)` 等价于 `= ANY (subquery)`。只要外层值等于子查询返回的某个值，条件就成立。规划器通常会把它转换成半连接，执行效率可以很高。

`ANY` 和 `ALL` 可以把比较运算扩展到集合。`x > ALL (s)` 表示 `x` 大于 `s` 中的每个元素，空集也满足这个条件，逻辑上称为“空真”。`x > ANY (s)` 表示 `x` 至少大于其中一个元素。

相关子查询引用外层查询中的列，例如上面的 `o.customer_id = c.id`。从逻辑上看，外层每一行都要执行一次子查询，但规划器常能将其优化为连接。

运行示例需要用到 `fruits` 和连接章节中创建的表。

```bash
$ psql -f source/scalar-and-in-subqueries.sql postgres
 id  |   name
-----+----------
 103 | fruit_3
(1 row)
 ...
```

**常见误区**
- 标量子查询返回多行会报错 *“more than one row returned by a subquery used as an expression”*。如果确实只想要第一行，就用明确的 `ORDER BY` 配合 `LIMIT 1`。
- `NOT IN (subquery)` 有个常见陷阱。如果子查询结果中含 NULL，即使没找到匹配值，判断结果也会是 NULL，无法通过 `WHERE` 筛选。用 `NOT EXISTS` 更稳妥。
- `SELECT` 列表中的相关子查询可能对外层每一行都执行一次。如果规划器无法优化，每次又要扫描整个内表，开销会达到 `O(outer * inner)`。子查询代价较高时，可以尝试改用 `LEFT JOIN` 加 `count() ... GROUP BY`。
- 把几千个值直接写进 `IN ('a', 'b', ...)` 虽然可行，却难以维护。对于动态生成的大列表，优先考虑与临时表或 `unnest(array)` 的结果连接。

**提示** 许多子查询可以改写成连接或 CTE，选择时主要看哪种更易读。只需要**一个值**时用子查询，需要**另一张表中的多行**时用连接，需要给中间结果命名时用后面将介绍的 CTE。

**动手练习** 查找编号等于平均编号（转换为整数后）的水果，执行 `SELECT * FROM fruits WHERE id = (SELECT avg(id)::integer FROM fruits);`。然后把示例中的相关子查询改写成 `LEFT JOIN + GROUP BY`，比较结果。

示例脚本 [scalar-and-in-subqueries.sql](../source/scalar-and-in-subqueries.sql)

下一章 [EXISTS 与派生表](37-exists-and-derived-tables.md)

[返回目录](../README.md)
