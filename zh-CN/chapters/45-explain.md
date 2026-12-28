# PostgreSQL 实例教程：用 EXPLAIN 阅读执行计划

`EXPLAIN` 展示 PostgreSQL **打算如何**执行一条查询，包括选用哪些索引、采用什么连接策略，以及预计每一步会产生多少行。`EXPLAIN ANALYZE` 会实际执行查询，在估算值旁边列出**实际**行数和耗时。对比两者就能判断规划器使用的统计信息是否可靠。要排查慢查询，先得学会读懂执行计划。

**本章要点**
- 从下往上阅读查询计划
- 区分预估行数和实际行数、估算成本和实际耗时
- 常见节点类型，包括 Seq Scan、Index Scan、Bitmap Heap Scan、Nested Loop、Hash Join、Merge Join、Sort 和 Aggregate
- 使用 `EXPLAIN ANALYZE`、`BUFFERS` 等选项
- 如何发现和纠正偏差很大的估算

```sql
-- 普通 EXPLAIN 只显示估算值
EXPLAIN SELECT * FROM orders_example WHERE customer_id = 1;

-- EXPLAIN ANALYZE 会实际执行查询并显示耗时
EXPLAIN ANALYZE SELECT * FROM orders_example WHERE customer_id = 1;

-- 用 BUFFERS 查看多少数据页命中缓存、多少需要读入
EXPLAIN (ANALYZE, BUFFERS)
  SELECT c.name, count(*) AS orders
  FROM customers_example c
  LEFT JOIN orders_example o ON o.customer_id = c.id
  GROUP BY c.name
  ORDER BY orders DESC;

-- 研究一个更复杂的执行计划
EXPLAIN ANALYZE
  WITH spend AS (
    SELECT customer_id, sum(total) AS s FROM orders_example GROUP BY customer_id
  )
  SELECT c.name, s.s
  FROM customers_example c
  LEFT JOIN spend s ON s.customer_id = c.id
  ORDER BY s.s DESC NULLS LAST;
```

阅读执行计划时，从**缩进最深的内层节点**向上看。每个节点代表一个步骤，子节点向父节点提供数据。节点中的各字段含义如下。

- **cost=startup..total** 是规划器估算的相对成本。第一个数表示产出首行所需的启动成本，第二个数表示产出全部行所需的总成本。
- **rows=N** 表示预估行数。
- **width=N** 表示预估的平均行宽，单位为字节。
- **actual time=startup..total** 在加上 `ANALYZE` 后显示，表示每次循环平均产出首行和全部行的实际耗时，单位为毫秒。
- **actual time 后的 rows=N** 表示每次循环平均实际返回的行数。
- **loops=N** 表示节点执行的次数。以嵌套循环连接为例，外侧每返回一行，内侧就会执行一次。

常见的扫描方式如下。

- **Seq Scan（顺序扫描）** 读取整张表。适合小表，大表中如果只取少量行，代价通常较高。
- **Index Scan（索引扫描）** 先查索引，再到表中读取匹配的行。适合匹配行很少的查询。
- **Index Only Scan（仅索引扫描）** 索引中包含所需的全部列。如果能通过可见性映射确认行可见，就无需再读取表中的行。
- **Bitmap Heap Scan / Bitmap Index Scan（位图堆扫描与位图索引扫描）** 先通过索引构建标记匹配位置的位图，再按数据页读取记录。适合匹配行较多的查询。

常见的连接策略如下。

- **Nested Loop（嵌套循环连接）** 对外侧的每一行，到内侧查找匹配行。外侧行数少、内侧有索引时很快。
- **Hash Join（哈希连接）** 通常用较小的一侧构建哈希表，再用较大一侧的行逐个查找，处理中等规模的连接时效率很高。
- **Merge Join（归并连接）** 两侧都按连接键排好序，再同步向前扫描。两侧已经有序（例如利用了索引）时尤其合适。

如果预估的 `rows=N` 和实际的 `rows=M` 相差几个数量级，规划器使用的统计信息可能已过时或无法准确反映数据分布。先运行 `ANALYZE table` 更新统计信息。

运行示例：

```bash
$ psql -f source/explain.sql postgres
                                  QUERY PLAN
-------------------------------------------------------------------------------
 Seq Scan on orders_example  (cost=0.00..1.04 rows=2 width=10)
   Filter: (customer_id = 1)
(2 rows)
 ...
```

**常见误区**
- 从上往下读容易忽略数据来源。从叶子节点读起，往上的各层都在处理下层传来的数据。
- 不要把 `cost=` 的数值当成实际耗时。它没有时间单位，主要用于在相同的成本设置下比较不同执行方案。
- `EXPLAIN ANALYZE` 会实际执行查询，`INSERT`、`UPDATE` 和 `DELETE` 也不例外。要在练习库中测试写操作，可以放进事务后回滚，例如 `BEGIN; EXPLAIN ANALYZE UPDATE ...; ROLLBACK;`。
- 表太小就很难看出优化效果。请用有代表性的数据测试，只有 10 行的表选择 Seq Scan 说明不了什么。

**提示** 把脱敏后的 `EXPLAIN ANALYZE` 结果粘贴到 <https://explain.depesz.com/> 或 <https://explain.dalibo.com/>，就能看到用颜色突出耗时步骤的执行计划图，排查生产环境的慢查询时很有帮助。

**动手练习** 在练习库中删除一个索引，运行 `EXPLAIN ANALYZE` 并记下执行计划。重建索引，再运行一次，观察计划有何变化。然后运行带连接的查询，例如 `EXPLAIN ANALYZE SELECT ... FROM customers_example c JOIN orders_example o ON o.customer_id = c.id;`，找出规划器选择的连接策略。

示例脚本 [explain.sql](../source/explain.sql)

下一章 [事务的开始、提交与回滚](46-begin-commit-rollback.md)

[返回目录](../README.md)
