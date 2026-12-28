# PostgreSQL 实例教程：事务的开始、提交与回滚

事务把多条语句合成一个整体，要么全部生效，要么全部撤销。用 `BEGIN`（或 `START TRANSACTION`）开始事务，用 `COMMIT` 提交更改，或用 `ROLLBACK` 放弃更改。即使没有显式开启事务，PostgreSQL 也会为每条独立语句隐式开启事务。需要分多步修改数据时，可以自己划定事务边界，保证数据一致。

**本章要点**
- 用 `BEGIN` 开始事务，用 `COMMIT` 或 `ROLLBACK` 结束事务
- 理解 ACID 特性，尤其是原子性与隔离性
- 了解单条语句的隐式事务
- 区分默认的 `READ COMMITTED`、`REPEATABLE READ` 和 `SERIALIZABLE` 隔离级别
- 认识 `ABORT` 命令和事务中止状态

```sql
-- 回滚这个事务
BEGIN;
DROP TABLE IF EXISTS tx_demo;
CREATE TABLE tx_demo (id integer PRIMARY KEY, val text);
INSERT INTO tx_demo VALUES (1, 'a');
ROLLBACK;

-- 假设运行前没有这张表，回滚后它仍不存在
SELECT count(*) FROM pg_tables WHERE tablename = 'tx_demo';

-- 提交这个事务
BEGIN;
CREATE TABLE tx_demo (id integer PRIMARY KEY, val text);
INSERT INTO tx_demo VALUES (1, 'a'), (2, 'b');
COMMIT;

SELECT * FROM tx_demo ORDER BY id;

-- 为接下来的事务设置隔离级别
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT count(*) FROM tx_demo;       -- 读取一致的快照
COMMIT;

-- 事务中的语句出错后，整个事务进入中止状态。
-- 回滚之前，后续普通语句都会失败。
BEGIN;
INSERT INTO tx_demo VALUES (1, 'duplicate');  -- 违反主键约束
-- 在这里继续执行普通语句会收到 “current transaction is aborted”。
ROLLBACK;

-- 清理
DROP TABLE tx_demo;
```

PostgreSQL 提供完整的 ACID 保证。

- **原子性**。事务内的更改要么全部生效，要么全部不生效。
- **一致性**。数据库检查约束，从一个有效状态转到另一个有效状态。
- **隔离性**。并发事务看不到彼此尚未提交的修改。具体隔离程度取决于隔离级别。
- **持久性**。在默认的持久化设置下，`COMMIT` 成功返回后，即使系统崩溃，已提交的更改也能保留。

默认级别是读已提交（`READ COMMITTED`），每条普通查询看到的是该语句开始时的数据库快照。可重复读（`REPEATABLE READ`）在事务内使用同一份快照，多次读取不会看到其他事务新提交的更改。可串行化（`SERIALIZABLE`）还会检查并发执行的结果能否用某种串行顺序解释，必要时中止事务。

事务中的语句一旦出错，事务就会进入中止状态。此后执行普通语句会收到 *“current transaction is aborted, commands ignored until end of transaction block”*，直到你执行 `ROLLBACK`。下一章会介绍如何用保存点从错误中恢复。

在练习库中运行脚本。示例输出只列出前半段，后面故意插入重复主键，看到 `tx_demo_pkey` 冲突是正常的。

```bash
$ psql -f source/begin-commit-rollback.sql postgres
BEGIN
DROP TABLE
CREATE TABLE
INSERT 0 1
ROLLBACK
 count
-------
     0
(1 row)
BEGIN
CREATE TABLE
INSERT 0 2
COMMIT
 id | val
----+-----
  1 | a
  2 | b
(2 rows)
 ...
```

**常见误区**
- 在交互式 psql 中，显式事务若忘记 `COMMIT`，断开连接时修改就会回滚。用 `\set AUTOCOMMIT off` 可以手动控制提交。默认的 `AUTOCOMMIT on` 会自动提交事务块之外的每条成功语句。
- 长事务可能持续持有行锁，妨碍自动清理进程回收失效的行版本。尽量缩短事务。
- PostgreSQL 的常见 DDL 也支持事务，因此可以在同一事务中既修改表结构（DDL），又修改数据（DML）。这一点与 MySQL 的许多 DDL 操作不同。
- 在 `READ COMMITTED` 下，如果其他事务在两次查询之间提交了修改，同一事务可能读到同一行的不同值。需要跨语句保持一致时，用 `REPEATABLE READ`。

**提示** 把有风险的脚本放进 `BEGIN; ... ROLLBACK;` 中试跑。`EXPLAIN`、`SELECT` 以及 `UPDATE`、`DELETE` 都会实际执行，最后回滚表数据的更改。确认无误后再改为 `COMMIT;`。序列取值等副作用不会随之回滚。

**动手练习** 脚本末尾会删表，先重新执行其中创建并提交两行数据的事务。打开两个 psql 会话。在 A 执行 `BEGIN; UPDATE tx_demo SET val = 'x' WHERE id = 1;`，暂不提交。在 B 执行 `SELECT * FROM tx_demo;`，应看到旧值。回到 A 执行 `COMMIT;`，再在默认隔离级别的 B 中查询，就能看到新值。

示例脚本 [begin-commit-rollback.sql](../source/begin-commit-rollback.sql)

下一章 [保存点](47-savepoints.md)

[返回目录](../README.md)
