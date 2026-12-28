# PostgreSQL 实例教程：用 UPDATE 更新数据

`UPDATE` 用于修改已有的行，基本写法是 `UPDATE table SET column = value WHERE condition`。省略 `WHERE` 子句会更新表中的每一行，这种错误最好只在自己的练习库里犯。动手前先用 `SELECT` 确认影响范围。对风险较大的更新，可以先放到 `BEGIN ... ROLLBACK` 中试运行，核对无误后再正式执行。

**本章要点**
- 一次更新一列、多列或多行
- 用 `WHERE` 限定更新范围
- 用 `UPDATE ... FROM` 根据另一张表的数据更新当前表
- 用 `RETURNING` 返回修改过的行
- 了解事务如何保护 `UPDATE` 操作，以及使用不当的风险

```sql
-- 更新一行中的一列
UPDATE fruits SET name = 'apricot' WHERE id = 1;

-- 更新另一行中的一列
UPDATE fruits SET name = 'blueberry' WHERE id = 2;

-- 用表达式更新数据，给每个 id 加上 1000
-- 为了让后续章节仍能找到原来的 id，这里先注释掉这条语句
-- UPDATE fruits SET id = id + 1000;

-- 用 UPDATE ... FROM 从另一张表获取新值
DROP TABLE IF EXISTS price_changes_example;
CREATE TABLE price_changes_example (id integer, new_name text);
INSERT INTO price_changes_example VALUES (3, 'chestnut'), (4, 'damson');

UPDATE fruits AS f
SET    name = pc.new_name
FROM   price_changes_example pc
WHERE  f.id = pc.id;

DROP TABLE price_changes_example;

-- 返回更新过的行
UPDATE fruits
SET    name = name        -- 值保持不变，仅用于演示
WHERE  id = 5
RETURNING id, name;

SELECT * FROM fruits ORDER BY id LIMIT 5;
```

`UPDATE` 支持事务。在你执行 `COMMIT` 之前，其他会话看不到这些修改，提交后何时可见取决于隔离级别。执行 `ROLLBACK` 则会撤销修改。`WHERE` 的用法与 `SELECT` 中相同。

`UPDATE ... FROM` 是 PostgreSQL 的扩展语法，可以根据另一张表的数据更新目标表。用 `FROM` 引入其他表，再用 `WHERE` 指定连接条件。相比在 `SET` 列表中写相关子查询，这种写法通常更清楚，有时也更快。

psql 返回的 `UPDATE n` 表示更新了多少行。`UPDATE 0` 表示更新了零行，常见原因是 `WHERE` 没有匹配任何数据。它能帮你发现应用代码中的拼写错误，或是已经不再成立的假设。

运行示例前，请先按前面章节的步骤创建并填充 `fruits` 表。

```bash
$ psql -f source/update.sql postgres
UPDATE 1
UPDATE 1
CREATE TABLE
INSERT 0 2
UPDATE 2
DROP TABLE
 id |    name
----+------------
  5 | elderberry
(1 row)
UPDATE 1
 id |    name
----+------------
  1 | apricot
  2 | blueberry
  3 | chestnut
  4 | damson
  5 | elderberry
(5 rows)
```

**常见误区**
- 忘写 `WHERE` 会更新整张表。提交后如果没有备份，就很难恢复。拿不准时，先执行 `BEGIN;`，运行 `UPDATE` 并核对行数，再决定是用 `COMMIT;` 提交，还是用 `ROLLBACK;` 回滚。
- 修改被外键引用的主键时，外键的 `ON UPDATE` 规则决定了修改会级联到子表、被拒绝，还是让子表的外键列变成 NULL 等。
- 即使把列更新为原值，数据库仍会加锁、触发 `BEFORE UPDATE` 触发器，通常还会重写该行。要避免无谓更新，可以加上 `WHERE col <> new_value`。如果可能有空值，改用 `WHERE col IS DISTINCT FROM new_value`。
- 在频繁写入的表上，长时间运行的 `UPDATE` 会持有行锁，导致更新相同行的其他事务等待。可把大批量更新拆成多个小事务。

**提示** 要先查看哪些行会受影响，可以用公用表表达式（CTE），先执行 `WITH affected AS (SELECT id FROM fruits WHERE ...) SELECT * FROM affected;`。确认无误后，把外层查询换成按这些 ID 更新的 `UPDATE` 语句。

**动手练习** 先把 `fruits` 中某一行的名称改掉。再用 `UPDATE fruits SET name = name || '!' WHERE id BETWEEN 1 AND 2 RETURNING *;` 查看哪些行变了。然后执行 `BEGIN; UPDATE fruits SET name = 'X'; SELECT * FROM fruits; ROLLBACK;`，再次查询，确认回滚已撤销这次修改。

示例脚本 [update.sql](../source/update.sql)

下一章 [用 DELETE 删除数据](27-delete.md)

[返回目录](../README.md)
