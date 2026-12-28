# PostgreSQL 实例教程：物化视图

物化视图把查询结果保存在磁盘上。每次读取时，数据库直接返回保存的行，无需重新执行查询。代价是数据可能过时，执行 `REFRESH` 之前，看到的仍是上次刷新时的结果。在 PostgreSQL 中，物化视图常用来缓存开销较大的聚合结果、搜索索引和预先计算的报表。

**本章要点**
- 创建和刷新物化视图
- 比较 `REFRESH MATERIALIZED VIEW` 与 `REFRESH MATERIALIZED VIEW CONCURRENTLY`
- 为物化视图建立索引
- 判断物化视图的数据是否过时
- 在物化视图、普通视图和缓存表之间做选择

```sql
-- 按客户汇总的物化视图
DROP MATERIALIZED VIEW IF EXISTS customer_spend_mv;
CREATE MATERIALIZED VIEW customer_spend_mv AS
SELECT c.id              AS customer_id,
       c.name            AS customer_name,
       count(o.id)       AS order_count,
       COALESCE(sum(o.total), 0) AS total_spent,
       max(o.id)         AS last_order_id
FROM customers_example c
LEFT JOIN orders_example o ON o.customer_id = c.id
GROUP BY c.id, c.name;

-- 像查表一样查询
SELECT * FROM customer_spend_mv ORDER BY total_spent DESC;

-- 物化视图存储实际数据，因此可以建索引
CREATE UNIQUE INDEX customer_spend_mv_pk ON customer_spend_mv (customer_id);
CREATE INDEX customer_spend_mv_total_idx ON customer_spend_mv (total_spent);

-- 再插入一笔订单，然后刷新
INSERT INTO orders_example VALUES (200, 1, 25.00);

-- 普通刷新会锁住物化视图，阻塞读取
REFRESH MATERIALIZED VIEW customer_spend_mv;

-- CONCURRENTLY 允许继续读取，要求物化视图上有合适的唯一索引。
REFRESH MATERIALIZED VIEW CONCURRENTLY customer_spend_mv;

SELECT * FROM customer_spend_mv ORDER BY total_spent DESC;

-- 查看物化视图、索引和填充状态。这里没有记录上次刷新时间。
SELECT schemaname, matviewname, hasindexes, ispopulated
FROM pg_matviews
WHERE schemaname = 'public';

DROP MATERIALIZED VIEW IF EXISTS customer_spend_mv;
```

物化视图像一张按需与查询结果同步的表。执行 `REFRESH MATERIALIZED VIEW name` 时，PostgreSQL 会重新执行底层 `SELECT`，替换已保存的行。默认刷新会获取 `ACCESS EXCLUSIVE` 锁，刷新期间其他会话无法读取该视图。

`REFRESH MATERIALIZED VIEW CONCURRENTLY` 允许其他会话继续读取。它需要合适的唯一索引来比对新旧结果，通常比普通刷新慢。若刷新期间必须提供查询服务，可以选择这种方式。

物化视图在磁盘上实际存储数据，可以建索引，也可以执行 `ANALYZE` 和 `VACUUM`。如果很多查询都要读取同一份计算成本很高的结果，用物化视图缓存就很合适。

本例需要 `customers_example` 和 `orders_example`。以下输出以第 29 章的初始数据为准。若已运行第 48 章，Alice 还会多一笔 99.00 的订单。

```bash
$ psql -f source/materialized-views.sql postgres
DROP MATERIALIZED VIEW
CREATE MATERIALIZED VIEW
 customer_id | customer_name | order_count | total_spent | last_order_id
-------------+---------------+-------------+-------------+---------------
           1 | Alice         |           2 |       80.00 |             2
           2 | Bob           |           0 |        0.00 |
           3 | Carol         |           0 |        0.00 |
(3 rows)
CREATE INDEX
CREATE INDEX
INSERT 0 1
REFRESH MATERIALIZED VIEW
REFRESH MATERIALIZED VIEW
 ...
```

**常见误区**
- 源表有变化时，物化视图不会自动更新。忘记刷新会让报表悄悄落后，可以用 cron 或其他调度工具定期刷新。要判断数据有多旧，可在调度日志中记录最近一次成功刷新的时间。
- `REFRESH ... CONCURRENTLY` 要求至少有一个覆盖所有行、只使用列名的 `UNIQUE` 索引，否则会报错。通常可选能唯一标识结果行的列，例如源表的主键。
- 外键不能引用物化视图，刷新也不会触发普通表上的行变更触发器。
- `REFRESH` 会从头执行原来的 `SELECT`。查询慢，刷新也慢。需要增量维护时，可以自行维护缓存表，或了解 `pg_ivm` 扩展。

**提示** 制作仪表盘时，可以每晚汇总一次前一天的指标，白天直接读取结果。如果数据延迟必须控制在一分钟以内，通常更适合在写入时同步更新，或使用普通视图。

**动手练习** 在脚本末尾删除物化视图之前，往 `orders_example` 插入几行。查询物化视图，确认总额没有变化。执行 `REFRESH MATERIALIZED VIEW customer_spend_mv;` 后再查。再插入几行，让另一个会话读取视图，同时用 `CONCURRENTLY` 刷新。

示例脚本 [materialized-views.sql](../source/materialized-views.sql)

下一章 [函数与 PL/pgSQL](50-functions-and-plpgsql.md)

[返回目录](../README.md)
