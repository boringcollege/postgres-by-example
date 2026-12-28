# PostgreSQL 实例教程：何时该建索引

按索引列筛选、排序或连接时，索引可能提高查询速度，但它也占用磁盘空间，拖慢 `INSERT`、`UPDATE` 和 `DELETE`。表很小时，即使有索引，规划器也可能选择顺序扫描。因此，考虑是否给某一列建索引时，先问自己“这条查询需要索引吗？哪种索引能帮上忙？”用 `EXPLAIN` 和 `pg_stat_user_indexes` 可以找到答案。

**本章要点**
- 权衡索引带来的读取提速、写入开销和磁盘占用
- 哪些查询能受益，包括等值、范围、连接和 ORDER BY 排序
- 为什么取值种类少的列通常难以从普通 B 树索引中获益
- 用 `pg_stat_user_indexes` 找出没被使用的索引
- 用 `ANALYZE` 更新统计信息

```sql
-- 对比建索引前后的执行计划
DROP INDEX IF EXISTS fruits_name_idx;
EXPLAIN (FORMAT TEXT) SELECT * FROM fruits WHERE name = 'apricot';

CREATE INDEX fruits_name_idx ON fruits (name);
ANALYZE fruits;   -- 更新规划器使用的统计信息

EXPLAIN (FORMAT TEXT) SELECT * FROM fruits WHERE name = 'apricot';

-- 范围查询也可能受益
EXPLAIN (FORMAT TEXT) SELECT * FROM fruits WHERE id BETWEEN 2 AND 4;

-- 查看索引使用统计，了解数据库实际使用了哪些索引
SELECT relname AS table_name,
       indexrelname AS index_name,
       idx_scan,
       idx_tup_read
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
ORDER BY idx_scan DESC
LIMIT 10;
```

以下场景通常适合使用 B 树索引。

- 在索引列上做**等值查找**（`WHERE x = ?`）。
- 做**范围扫描**（`WHERE x BETWEEN ? AND ?`、`WHERE x < ?`）。
- 按索引列做**连接**（`JOIN ... ON parent.id = child.parent_id`）。尤其值得考虑在外键列上建索引。
- **`ORDER BY`** 指定的列及排序方向与索引匹配。
- **固定前缀的 LIKE 匹配**（`LIKE 'abc%'`），且排序规则和运算符类支持这种查找。

以下场景中，索引可能帮助很小，甚至完全用不上。

- 查询本就要读取表中很大一部分行。有时匹配比例达到 5% 到 10% 就可能改用顺序扫描，实际分界点取决于数据和运行环境。
- 列的不同取值很少，例如 `is_active boolean`。查询占多数的那个值时，索引通常帮助不大。
- 条件中对列调用了函数，例如 `WHERE lower(email) = ...`，而表上没有对应的表达式索引。
- 表很小，顺序扫描的开销低于通过索引查找的开销。

对于小表，即使已有索引，规划器也经常优先选择 `Seq Scan`。如果整张表只占一两个数据页，直接读完整张表比先查索引更划算。这正是规划器在发挥作用。

`ANALYZE table` 会更新规划器选择执行计划时使用的统计信息。大量数据变动后，建议运行一次。自动清理进程（autovacuum）会在数据变动量达到一定阈值后自动触发分析，但有时也需要手动执行。

运行示例前，请先建好 `fruits` 表。

```bash
$ psql -f source/when-to-index.sql postgres
                        QUERY PLAN
----------------------------------------------------------
 Seq Scan on fruits  (cost=0.00..1.10 rows=1 width=14)
   Filter: (name = 'apricot'::text)
(2 rows)
CREATE INDEX
ANALYZE
                        QUERY PLAN
----------------------------------------------------------
 Index Scan using fruits_name_idx on fruits  (cost=0.14..8.16 rows=1 width=14)
   Index Cond: (name = 'apricot'::text)
(2 rows)
 ...
```

**常见误区**
- 不要为了将来“也许”会运行的查询预先建索引。每个索引都会增加写入负担，应根据实际负载决定。
- 注意彼此覆盖的索引。已有 `(a, b)` 时，如果只考虑按 `a` 做**等值查找**，单列索引 `(a)` 可能多余。范围扫描的情况还需单独评估。
- 在索引列上调用函数会影响索引的使用。例如 `WHERE upper(name) = 'X'` 通常无法用 `name` 上的普通索引来定位匹配行。可以建表达式索引或改写查询。
- 长期使用后索引可能膨胀。可以定期检查，必要时用 `REINDEX CONCURRENTLY` 重建索引以减少空间占用。

**提示** 一条常见的经验是给外键列建索引。缺少索引可能拖慢连接，也可能让级联删除扫描整个子表。PostgreSQL 会自动给主键建索引，**不会**自动给引用其他表的外键列建索引。

**动手练习** 在创建索引前后分别运行 `EXPLAIN ANALYZE`（会实际执行查询），对比行数和耗时。然后故意建一个不太有用的索引，例如给布尔列建索引，看看规划器会不会忽略它。

示例脚本 [when-to-index.sql](../source/when-to-index.sql)

下一章 [用 EXPLAIN 阅读执行计划](45-explain.md)

[返回目录](../README.md)
