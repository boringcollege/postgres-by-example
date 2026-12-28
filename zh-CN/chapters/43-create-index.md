# PostgreSQL 实例教程：用 CREATE INDEX 创建索引

**索引**是一种辅助数据结构，能让 PostgreSQL 按列值定位记录，省去扫描整张表的工夫。声明主键时会自动创建索引。其他列是否建索引由你决定，语法是 `CREATE INDEX idx ON table (col)`。默认的 B 树索引用途最广，能加速等值查询（`=`）、范围查询（`<`、`>`、`BETWEEN`）、前缀匹配（`LIKE 'abc%'`）和 `ORDER BY` 排序。PostgreSQL 还提供 GIN（适合全文检索、数组和 jsonb）、GiST（适合范围和几何数据）、BRIN（适合数据自然有序的超大表）、Hash 和 SP-GiST。

**本章要点**
- 在一列或多列上创建 B 树索引
- 给索引命名并列出已有索引
- 多列索引中的列顺序如何影响查询
- 部分索引与表达式索引
- 在生产环境中使用 `CREATE INDEX CONCURRENTLY`

```sql
-- 单列 B 树索引
CREATE INDEX IF NOT EXISTS fruits_name_idx ON fruits (name);

-- 多列索引，列的顺序很重要
-- 适合按 customer_id 或按 (customer_id, id) 筛选的查询。
CREATE INDEX IF NOT EXISTS orders_customer_idx
  ON orders_example (customer_id, id);

-- 部分索引只包含符合条件的行，体积小，查询快。
CREATE INDEX IF NOT EXISTS tasks_open_idx
  ON tasks_example (id) WHERE done = false;

-- 表达式索引让使用 LOWER(email) 的查询也能利用索引。
-- （用专门的示例表避免干扰其他数据）
DROP TABLE IF EXISTS people_example;
CREATE TABLE people_example (id integer PRIMARY KEY, email text);
INSERT INTO people_example VALUES (1, 'Alice@example.com'), (2, 'bob@example.com');
CREATE INDEX people_lower_email_idx ON people_example (lower(email));

-- 试用这个索引
SELECT * FROM people_example WHERE lower(email) = 'alice@example.com';

-- 列出表上的索引
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename IN ('fruits', 'orders_example', 'tasks_example', 'people_example')
ORDER BY tablename, indexname;
```

B 树是一种有序的平衡树，支持 `=`、`<`、`>`、`BETWEEN`、`IS NULL` 和 `ORDER BY`。排序规则和运算符类合适时，也支持 `LIKE 'prefix%'` 这类开头固定的前缀匹配。B 树是默认索引类型，通常也是数据库中最常见的一类索引。

使用多列索引时，要注意**最左前缀**。例如 `(a, b, c)` 索引很适合按 `a`、`(a, b)` 或 `(a, b, c)` 筛选。只按 `b` 或 `(b, c)` 筛选时，通常难以高效缩小扫描范围。安排列顺序时，优先考虑常用于筛选且能排除大量无关行的列。

部分索引只收录条件为真的行。比如只有少数行满足 `is_active = true`，而查询又经常只关心这些行，部分索引就可以跳过其余大部分记录，体积更小，查询也更快。表达式索引则能索引变换后的值，例如 `lower(email)` 或 `(data ->> 'name')`。给 `lower(email)` 建索引，就能加速 `WHERE lower(email) = 'x'` 这样的查询。

`CREATE INDEX CONCURRENTLY` 允许建索引期间继续写入数据。它需要扫描表两次，耗时更长，但在不能长时间阻塞写入的生产环境中很有用。

运行示例需要用到前面章节创建的表。

```bash
$ psql -f source/create-index.sql postgres
CREATE INDEX
CREATE INDEX
CREATE INDEX
DROP TABLE
CREATE TABLE
INSERT 0 2
CREATE INDEX
 id |        email
----+---------------------
  1 | Alice@example.com
(1 row)
 ...
```

**常见误区**
- 索引建得太多会增加写入开销。`INSERT`、修改索引列的 `UPDATE` 和 `DELETE` 都会带来索引维护成本。对于写入频繁的表，用不到的索引只会增加负担。
- 单独给取值很少的列（如布尔列 `is_active`）建索引通常帮助不大，规划器可能仍选择顺序扫描。可以考虑和其他列组合，或创建部分索引。
- 索引命名不统一会增加排查难度。可以约定使用 `tablename_column_idx` 这样的格式。
- 不带 `CONCURRENTLY` 的 `CREATE INDEX` 会持有 `SHARE` 表锁，在构建期间阻塞写入。在需要保持写入的生产环境中，优先考虑 `CONCURRENTLY`，但它不能在事务块内执行。

**提示** `pg_stat_user_indexes` 的 `idx_scan` 字段记录每个索引的扫描次数。可以定期查看，连续几周扫描次数为零的索引值得评估是否可以删除。

**动手练习** 给 `customer_id` 单独建一个索引，再给 `(customer_id, total)` 建一个组合索引。执行 `EXPLAIN SELECT * FROM orders_example WHERE customer_id = 1 ORDER BY total;`，观察规划器选择了哪个索引。最后删除练习中没用到的索引。

示例脚本 [create-index.sql](../source/create-index.sql)

下一章 [何时该建索引](44-when-to-index.md)

[返回目录](../README.md)
