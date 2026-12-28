# PostgreSQL 实例教程：用 WHERE 筛选行

`WHERE` 用于筛选行。它位于 `FROM` 和 `ORDER BY` 之间，PostgreSQL 只保留条件结果为真的行。条件为假或 `NULL` 的行都会被排除。这种三值逻辑是 SQL 的特点，初学者经常因此出错，值得尽早掌握。

**本章要点**
- 用比较运算符（`=`、`<>`、`<`、`>`、`<=`、`>=`）筛选行
- 用 `LIKE` 匹配模式，用 `ILIKE` 忽略大小写
- 用 `AND`、`OR`、`NOT` 组合条件
- 用 `IN` 判断是否在列表中，用 `BETWEEN` 判断是否在指定范围内
- 理解 `= NULL` 为什么无效，以及如何正确判断空值

```sql
-- 判断相等关系和大小关系
SELECT schemaname, tablename
FROM pg_tables
WHERE schemaname = 'pg_catalog'
ORDER BY tablename
LIMIT 3;

-- 模式匹配，% 匹配任意长度的字符串，_ 匹配单个字符
SELECT tablename
FROM pg_tables
WHERE tablename LIKE 'pg_a%'
ORDER BY tablename
LIMIT 5;

-- 忽略大小写的 ILIKE（PostgreSQL 扩展）
SELECT tablename FROM pg_tables WHERE tablename ILIKE 'PG_Class' LIMIT 1;

-- 组合多个条件
SELECT tablename
FROM pg_tables
WHERE schemaname = 'pg_catalog'
  AND tablename LIKE 'pg_%'
  AND tablename NOT LIKE 'pg_stat_%'
ORDER BY tablename
LIMIT 5;

-- 用 IN 判断值是否在列表中
SELECT tablename
FROM pg_tables
WHERE tablename IN ('pg_class', 'pg_database', 'pg_namespace')
ORDER BY tablename;

-- 用 BETWEEN 从生成的序列中筛选指定范围，包含两端
SELECT n FROM generate_series(1, 10) AS n WHERE n BETWEEN 3 AND 7;
```

`LIKE` 是 SQL 标准的模式匹配运算符。`%` 匹配任意长度的字符串（包括空串），`_` 恰好匹配一个字符。PostgreSQL 扩展 `ILIKE` 可以忽略大小写，虽然方便，但通常无法利用普通 B 树索引来加速字母前缀匹配，可能比 `LIKE` 慢。更复杂的匹配可以用 `~`（正则表达式）、`~*`（忽略大小写的正则表达式），也可以用后面会介绍的全文检索。

`AND` 的优先级高于 `OR`，因此 `A AND B OR C` 等价于 `(A AND B) OR C`。不确定时就加上括号，日后重读也更容易。`IN (...)` 可以看成 `= ANY (ARRAY[...])` 的简写，相当于用一串 `OR` 连接多个相等判断。

运行示例：

```bash
$ psql -f source/where.sql postgres
 schemaname |  tablename
------------+--------------
 pg_catalog | pg_aggregate
 pg_catalog | pg_am
 pg_catalog | pg_amop
(3 rows)
 ...
```

**常见误区**
- `= NULL` 和 `<> NULL` 的结果都是 `NULL`，永远不会为真。应使用 `IS NULL` 和 `IS NOT NULL`。习惯了其他语言的开发者也容易在这里出错。
- 如果子查询含有 `NULL`，`NOT IN (subquery)` 对没有匹配项的行会返回 `NULL`，这些行也会被过滤掉。子查询可能返回空值时，优先考虑 `NOT EXISTS`。
- `LIKE 'abc'` 匹配不到 `'ABC'`。可以使用 `ILIKE`，或对两边都调用 `LOWER()`。注意 `LOWER(col) = 'abc'` 无法直接利用 `col` 上的普通索引，经常这样查询时可为 `LOWER(col)` 创建表达式索引。
- 小心 `IN ('a', 'b', NULL)`。列表中的 `NULL` 无助于匹配空值，换成 `NOT IN` 后还可能出现意想不到的结果。

**提示** 按文本前缀筛选时，`WHERE name LIKE 'foo%'` 在排序规则合适时可以利用 B 树索引。`WHERE name LIKE '%foo'`（后缀）和 `'%foo%'`（子串）无法用同样的方式加速，可以考虑三元组索引（`pg_trgm` 扩展）。

**动手练习** 将条件改为 `WHERE schemaname = 'public'`。如果 `public` 中还没有表，就会返回零行。然后试试 `WHERE tablename ~ '^pg_a.*'`，观察正则表达式的匹配结果。

示例脚本 [where.sql](../source/where.sql)

下一章 [用 ORDER BY 排序](05-order-by.md)

[返回目录](../README.md)
