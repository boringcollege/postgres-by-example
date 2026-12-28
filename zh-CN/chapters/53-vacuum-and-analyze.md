# PostgreSQL 实例教程：用 VACUUM 和 ANALYZE 维护数据库

PostgreSQL 采用多版本并发控制（MVCC）。`UPDATE` 会写入新版本，旧版本在不再被任何事务需要后才可清理。`DELETE` 也只做删除标记，数据仍留在磁盘上。`VACUUM` 回收这些空间，还能防范事务 ID 回卷带来的问题。`ANALYZE` 更新统计信息，帮助规划器选择合适的执行计划。自动清理进程（autovacuum）会执行这两项工作。日常运维时，还要知道它们各自做什么、何时需要手动介入。

**本章要点**
- 理解 MVCC 为什么会留下失效行版本，以及 `VACUUM` 如何处理它们
- 区分 `VACUUM`、`VACUUM FULL` 和 `VACUUM ANALYZE`
- 了解 `ANALYZE` 计算的统计信息
- 通过 `pg_stat_user_tables` 查看自动清理情况
- 了解事务 ID 回卷的风险以及为什么必须及时清理

```sql
-- 查看各表的自动清理统计信息
SELECT relname, n_live_tup, n_dead_tup,
       last_vacuum, last_autovacuum,
       last_analyze, last_autoanalyze
FROM pg_stat_user_tables
WHERE schemaname = 'public'
ORDER BY n_dead_tup DESC
LIMIT 5;

-- 手动清理表并收集统计信息
VACUUM (VERBOSE) fruits;
ANALYZE VERBOSE fruits;

-- 常用的手动操作，用 VACUUM ANALYZE 一次完成两项工作
VACUUM ANALYZE fruits;

-- 查看规划器为某列保存的统计信息
SELECT attname, n_distinct, most_common_vals, most_common_freqs
FROM pg_stats
WHERE schemaname = 'public' AND tablename = 'fruits';

-- 根据 pg_stat_user_tables 中的有效行数和失效行数粗略判断表膨胀情况
-- 如需更精确的统计，可以使用 pgstattuple 扩展。

-- VACUUM FULL 重写整张表，回收空间，期间持有排他锁。
-- 谨慎使用。
-- VACUUM FULL fruits;
```

MVCC 让查询可以读取一致的快照，普通读写通常无需互相等待，从而支持高并发。代价是表中会留下失效行版本。`VACUUM` 扫描表，把可回收空间标记为可复用，再更新可见性映射。这份按页记录的位图能让仅索引扫描在页面中的行对所有事务都可见时省去访问表页的步骤。

普通 `VACUUM` 通常把空间留给同一张表的新行复用，并不会直接归还给操作系统。`VACUUM FULL` 把整张表重写到新文件中，再释放旧文件。它能收回磁盘空间，但耗时较长，还要获取 `ACCESS EXCLUSIVE` 锁。日常维护尽量交给自动清理进程。

`ANALYZE` 通过抽样更新 `pg_statistic`。规划器根据不同值的数量、最常见的值和直方图等统计信息估算行数，选择执行计划。统计信息过时可能导致计划不佳。

autovacuum 根据每张表的变化量自动执行 `VACUUM` 和 `ANALYZE`，相关参数包括 `autovacuum_vacuum_scale_factor` 和 `autovacuum_analyze_scale_factor`。大多数日常负载可以自动处理。集中批量写入、导入大量数据，或小表频繁更新时，可能需要手动维护或单独调整阈值。即使数据变化很少，系统也需要定期冻结旧事务 ID，避免回卷后误判行的可见性。

准备好 `fruits` 表后运行以下命令。

```bash
$ psql -f source/vacuum-and-analyze.sql postgres
 relname | n_live_tup | n_dead_tup | last_vacuum | ...
---------+------------+------------+-------------+----
 ...
INFO:  vacuuming "public.fruits"
INFO:  ...
VACUUM
 ...
```

**常见误区**
- 为节省资源而关闭自动清理，通常得不偿失。失效行版本越积越多，查询越来越慢，最后集中清理的开销往往更高。
- 繁忙的表执行 `VACUUM FULL` 时，读写都会被阻塞。需要在线整理空间时，可以评估 `pg_repack` 扩展。
- 批量导入后忘了执行 `ANALYZE`，规划器可能在自动分析之前一直沿用旧统计信息。大批量导入后可以手动执行 `ANALYZE schema.table;`。
- 长事务可能使清理进程无法回收其快照仍能看到的行版本。留意 psql 中尚未结束的事务，在 `pg_stat_activity` 中检查 `state = 'idle in transaction'` 的会话。

**提示** 可以通过 `pg_stat_user_tables.n_dead_tup` 估计清理需求。如果频繁写入的表上 `n_dead_tup / n_live_tup` 长期偏高，自动清理可能跟不上。可按表调整阈值，例如 `ALTER TABLE t SET (autovacuum_vacuum_scale_factor = 0.02);`。

**动手练习** 在练习表上多次执行 `UPDATE`，然后查看 `pg_stat_user_tables` 中的 `n_dead_tup`。运行 `VACUUM` 后再查一次。在执行 `ANALYZE` 前后，对同一条查询分别运行 `EXPLAIN ANALYZE`，比较行数估计是否变化。

示例脚本 [vacuum-and-analyze.sql](../source/vacuum-and-analyze.sql)

下一章 [用 pg_dump 和 pg_restore 备份与恢复](54-pg-dump-and-restore.md)

[返回目录](../README.md)
