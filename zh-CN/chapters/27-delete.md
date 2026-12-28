# PostgreSQL 实例教程：用 DELETE 删除数据

`DELETE FROM table` 用于删除行。和 `UPDATE` 一样，`WHERE` 子句决定了操作只影响指定行，还是波及整张表。`DELETE` 也支持事务，可以用 `ROLLBACK` 撤销。与一次清空整表的 `TRUNCATE` 相比，`DELETE` 可以筛选要删除的行，逐行执行删除触发器并检查外键约束。

**本章要点**
- 用 `DELETE FROM ... WHERE` 删除行
- 了解为什么有了 `DELETE` 还需要 `TRUNCATE`
- 用 `DELETE ... USING` 连接来源表
- 用 `RETURNING` 返回已删除的行
- 理解事务保护、外键级联和触发器的作用

```sql
-- 在练习副本中演示，避免清空 fruits
DROP TABLE IF EXISTS to_delete;
CREATE TABLE to_delete AS SELECT * FROM fruits;

-- 删除一行
DELETE FROM to_delete WHERE id = 1;

-- 删除名称在指定集合中的行
DELETE FROM to_delete WHERE name IN ('chestnut', 'damson');

-- 删除并返回被删除的行
DELETE FROM to_delete WHERE id = 5 RETURNING id, name;

-- 用 DELETE ... USING 根据另一张表中的数据删除行
DROP TABLE IF EXISTS keep;
CREATE TABLE keep (id integer);
INSERT INTO keep SELECT id FROM to_delete LIMIT 1;

DELETE FROM to_delete AS d USING keep k WHERE d.id = k.id;

SELECT * FROM to_delete ORDER BY id;

-- 清理示例表
DROP TABLE to_delete;
DROP TABLE keep;
```

`DELETE` 在数据库内部逐行删除数据，触发行级触发器并检查外键。对于普通持久表，每行的删除操作还会记入预写日志（WAL），以便恢复时重放。事务也可以回滚。这些保障会带来一定的性能开销。

`TRUNCATE table` 一次清空整张表，跳过逐行删除触发器，在大表上通常快得多。需要相应的触发器时，可以单独定义 `ON TRUNCATE` 触发器。在同一事务中执行 `TRUNCATE` 后再执行 `ROLLBACK`，数据会恢复。但该操作需要 `ACCESS EXCLUSIVE` 锁，而且会清空表中所有数据。它适合清理暂存表，对生产数据使用前务必仔细核对。

`DELETE ... USING` 类似于 `UPDATE ... FROM`。它让你连接到表 `s`，删除表 `t` 中能与 `s` 匹配的行。

运行示例前，请先按前面章节的步骤创建并填充 `fruits` 表。

```bash
$ psql -f source/delete.sql postgres
DROP TABLE
SELECT 8
DELETE 1
DELETE 2
 id |    name
----+------------
  5 | elderberry
(1 row)
DELETE 1
CREATE TABLE
INSERT 0 1
DELETE 1
 id |  name
----+--------
  3 | cherry
  4 | date
...
```

**常见误区**
- 忘写 `WHERE`。和 `UPDATE` 一样危险，后果可能更严重。请先用相同条件执行 `SELECT count(*) FROM t WHERE same_condition;`，确认将要删除的行数。
- 存在 `ON DELETE CASCADE` 外键时，一次 `DELETE` 可能连带删除多张子表中的数据。执行前要核查级联范围。
- `DELETE` 不会立即释放磁盘空间。旧行版本失效后，`VACUUM` 才能回收空间供表内复用。大量删除后，可以执行 `VACUUM (VERBOSE) t;` 回收空间，再用 `ANALYZE` 刷新统计信息。
- 应用中常用软删除，即设置 `deleted_at` 列来标记删除，保留原行。选定一种删除策略后，要在各处一致执行。

**提示** 需要删除海量数据时，可以分批执行，例如 `DELETE FROM logs WHERE created_at < now() - interval '30 days' AND id IN (SELECT id FROM logs WHERE created_at < ... LIMIT 10000);`。每批单独提交，既能缩短持锁时间，也能让自动清理进程跟上进度。

**动手练习** 向临时表插入一行，再删除它。然后试试 `BEGIN; DELETE FROM fruits; SELECT count(*) FROM fruits; ROLLBACK; SELECT count(*) FROM fruits;`，回滚后行数应该恢复。最后在临时表上试试 `TRUNCATE`。

示例脚本 [delete.sql](../source/delete.sql)

下一章 [用 RETURNING 返回变更结果](28-returning.md)

[返回目录](../README.md)
