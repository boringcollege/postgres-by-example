# PostgreSQL 实例教程：用 ORDER BY 排序

`ORDER BY` 对结果集排序。没有它，行的顺序就没有保证。PostgreSQL 可以按执行计划方便的顺序返回行，同一条查询多次运行的顺序也可能不同。如果应用依赖返回顺序，就要明确写出来。

**本章要点**
- 用 `ORDER BY column` 排序
- 区分 `ASC`（默认升序）和 `DESC`（降序）
- 用多列排序处理排序值相同的行
- 用 `NULLS FIRST` 或 `NULLS LAST` 控制空值的位置
- 按表达式或输出列的位置排序

```sql
-- 默认升序
SELECT tablename
FROM pg_tables
WHERE schemaname = 'pg_catalog'
ORDER BY tablename
LIMIT 4;

-- 降序
SELECT tablename
FROM pg_tables
WHERE schemaname = 'pg_catalog'
ORDER BY tablename DESC
LIMIT 4;

-- 按多列排序，先按模式排序，再在同一模式内按名称排序
SELECT schemaname, tablename
FROM pg_tables
ORDER BY schemaname, tablename
LIMIT 5;

-- 指定空值位置，ASC 默认使用 NULLS LAST，DESC 默认使用 NULLS FIRST
SELECT * FROM (VALUES (1), (NULL), (2)) AS t(n) ORDER BY n NULLS FIRST;

-- 按表达式排序
SELECT tablename, length(tablename) AS len
FROM pg_tables
WHERE schemaname = 'pg_catalog'
ORDER BY length(tablename) DESC
LIMIT 3;
```

`ORDER BY tablename` 默认按升序（`ASC`）排列，`DESC` 则按降序排列。两行的第一个排序键相同时，就比较第二个，以此类推。排序键可以是表达式，即使它没有出现在查询的输出列中。也可以按**输出列的位置**排序（`ORDER BY 1, 2`），不过直接写列名更易读。

注意空值的默认位置。升序时 `NULL` 排在最后，降序时排在最前。可以用 `NULLS FIRST` 或 `NULLS LAST` 覆盖默认设置。如果应用始终要求空值排在最后，就要明确指定，否则以后有人把 `ASC` 改成 `DESC` 时就可能出错。

运行示例：

```bash
$ psql -f source/order-by.sql postgres
 tablename
--------------
 pg_aggregate
 pg_am
 pg_amop
 pg_amproc
(4 rows)

   tablename
-----------------
 pg_user_mapping
 pg_type
 pg_ts_template
 pg_ts_parser
(4 rows)
 ...
```

**常见误区**
- 文本排序结果可能不符合预期。文本遵循数据库的**排序规则**（如 `en_US.UTF-8`），可能忽略大小写或特殊处理重音符号。要按字节顺序排序，可以用 `ORDER BY col COLLATE "C"`。
- 使用 `LIMIT` 时忘了写 `ORDER BY`。单独使用 `LIMIT 10` 得到的是任意十行，未必是最早或最小的十行。分页必须有确定的顺序。
- 首个排序键相同的两行，先后顺序不确定。可以把主键放在最后，确保顺序唯一，例如 `ORDER BY created_at DESC, id DESC`。
- 大结果集的排序成本可能很高。如果索引的顺序与查询要求一致，PostgreSQL 就有机会利用索引省去排序步骤。

**提示** 列出近期活动时，可以按 `created_at DESC, id DESC` 排序。即使多行的时间戳相同，也有 `id` 确定先后顺序，分页时就能保持一致。

**动手练习** 加上第二个排序列，使用 `ORDER BY schemaname, tablename` 让同一模式的表排在一起，再按表名排序。然后按 `length(tablename) DESC` 排序，看看哪个系统目录表的名字最长。

示例脚本 [order-by.sql](../source/order-by.sql)

下一章 [用 SELECT 从表中查询](06-select-from-table.md)

[返回目录](../README.md)
