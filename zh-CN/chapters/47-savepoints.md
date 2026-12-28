# PostgreSQL 实例教程：保存点

保存点是事务中带名字的标记。执行 `ROLLBACK TO SAVEPOINT name` 可以撤销标记之后的操作，保留此前的工作。借助保存点，PostgreSQL 能实现类似嵌套事务的效果。遇到可能失败的步骤时，可以先做标记，即使出错也能恢复并继续执行。应用框架也用它来模拟嵌套事务。

**本章要点**
- 用 `SAVEPOINT name` 设置保存点
- 回滚到保存点
- 释放保存点
- 从事务内部的错误中恢复
- 理解保存点与 `BEGIN`、`COMMIT` 的关系

```sql
-- 准备示例数据
BEGIN;
DROP TABLE IF EXISTS sp_demo;
CREATE TABLE sp_demo (id integer PRIMARY KEY);

INSERT INTO sp_demo VALUES (1);
SAVEPOINT after_one;

INSERT INTO sp_demo VALUES (2);
SAVEPOINT after_two;

INSERT INTO sp_demo VALUES (3);

-- 只撤销最后一次插入
ROLLBACK TO SAVEPOINT after_two;

-- 回到 after_two 后，表中只剩 1 和 2，3 已被撤销
SELECT * FROM sp_demo ORDER BY id;

-- 确认无需再回到该保存点时将它释放
RELEASE SAVEPOINT after_one;

-- 从事务中途发生的错误中恢复
SAVEPOINT before_risky;
-- 这次插入会因主键重复而失败
DO $$ BEGIN
  INSERT INTO sp_demo VALUES (2);
EXCEPTION WHEN unique_violation THEN
  RAISE NOTICE 'duplicate caught — continuing';
END $$;
-- 也可以不用 PL/pgSQL，在语句失败后执行 ROLLBACK TO before_risky，再继续操作。

SELECT * FROM sp_demo ORDER BY id;

COMMIT;

DROP TABLE IF EXISTS sp_demo;
```

`SAVEPOINT name` 在事务中做个标记。`ROLLBACK TO SAVEPOINT name` 撤销从标记到现在的操作，事务仍可继续，最终可以 `COMMIT`。`RELEASE SAVEPOINT name` 则移除标记，之后无法再回到这里，已经完成的工作会保留。

应用框架常用保存点模拟“嵌套事务”。代码在事务中再次调用 `begin_transaction` 时，驱动程序可以设置一个保存点。内层代码请求回滚时，驱动只回滚到这个保存点。

保存点对错误恢复尤其有用。语句出错会让事务进入中止状态，后续普通语句都会失败。若事先设置了保存点，就可以用 `ROLLBACK TO SAVEPOINT before_risky` 恢复事务，继续执行后面的操作。

运行以下命令。脚本演示基础操作，上面代码中的异常处理可在 psql 中另行尝试。

```bash
$ psql -f source/savepoints.sql postgres
BEGIN
DROP TABLE
CREATE TABLE
INSERT 0 1
SAVEPOINT
INSERT 0 1
SAVEPOINT
INSERT 0 1
ROLLBACK
 id
----
  1
  2
(2 rows)
RELEASE
 ...
COMMIT
```

**常见误区**
- 保存点有开销。某些 ORM 会在一个事务中创建数千个保存点，代价可能很高。
- 执行 `ROLLBACK TO SAVEPOINT s` 后，`s` 仍在，可以再次回滚到这里。要删除它，请用 `RELEASE`。
- `RELEASE SAVEPOINT s` 只移除标记。只有外层事务的 `COMMIT` 才能提交更改。
- 保存点必须位于显式事务内。在事务外执行 `SAVEPOINT s;` 会报错。

**提示** ORM 常用保存点隔离测试。每个测试结束后回滚到相应保存点，避免测试数据影响下一项测试。可以了解一下 `pytest-postgresql` 和 RSpec 的事务型测试夹具。

**动手练习** 再设一个保存点，多插入几行，然后用 `ROLLBACK TO` 回到第一个保存点，观察它之后的更改是否全部撤销。再试试错误恢复流程，按顺序执行 `BEGIN;`、插入一行、`SAVEPOINT s;`、插入一行重复数据、`ROLLBACK TO SAVEPOINT s;`、插入一行有效数据、`COMMIT;`。

示例脚本 [savepoints.sql](../source/savepoints.sql)

下一章 [用 CREATE VIEW 创建视图](48-create-view.md)

[返回目录](../README.md)
