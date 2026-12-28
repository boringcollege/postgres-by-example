# PostgreSQL 实例教程：用 CREATE TABLE 建表

PostgreSQL 用表存储数据。用 `CREATE TABLE` 新建表时，要列出各列的名称和数据类型。建表时还可以设置默认值、约束、索引和外键，不过最简单的表只需要表名和列清单。本章先从简单的表入手，后面再专门讲约束。

**本章要点**
- 用 `CREATE TABLE` 定义表
- 为每一列选择数据类型，如 `integer`、`text`
- 用 `DROP TABLE IF EXISTS` 让建表脚本可以反复执行，且每次都得到相同的表结构
- 查看 `public` 模式中的表
- 区分临时表（`TEMP TABLE`）、普通表和不记录预写日志的表（`UNLOGGED TABLE`）

```sql
-- 如果表已存在，先删除它，以便重复运行脚本
DROP TABLE IF EXISTS fruits;

-- 最简单的表，只有 id 和 name 两列
CREATE TABLE fruits (
  id   integer,
  name text
);

-- 确认当前模式中已有这张表
SELECT schemaname, tablename
FROM pg_tables
WHERE tablename = 'fruits';

-- 查看各列及其类型
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'fruits'
ORDER BY ordinal_position;
```

`fruits` 有两列，分别是 `id`（32 位有符号整数）和 `name`（变长文本）。`CREATE TABLE` 中列的排列顺序决定了每行中各字段的物理存储顺序。对于列很多的宽表，把定长列放在一起有助于节省存储空间。小表通常不必考虑这一点。

`DROP TABLE IF EXISTS` 只在表存在时删除它。如果省略 `IF EXISTS`，在刚建好的空数据库里执行就会报错。配合 `CREATE TABLE`，你可以在调整表结构时反复运行脚本，每次都从空表开始。生产环境中不要贸然删表，应使用数据库迁移工具管理变更。

`CREATE TABLE` 还有几种值得了解的用法。

- `CREATE TEMP TABLE`（也可写成 `CREATE TEMPORARY TABLE`）创建临时表。它只在当前会话中可见，会话结束后自动删除。
- `CREATE UNLOGGED TABLE` 创建的表不为数据变更写入预写日志，写入速度更快，但服务器崩溃后表中数据会被清空。它适合存放可以重新生成的派生数据或暂存数据。
- `CREATE TABLE ... (LIKE other_table INCLUDING ALL)` 复制另一张表的结构。
- `CREATE TABLE ... AS SELECT ...` 根据查询结果建表并填入数据，简称 *CTAS*。

运行示例：

```bash
$ psql -f source/create-table.sql postgres
DROP TABLE
CREATE TABLE
 schemaname | tablename
------------+-----------
 public     | fruits
(1 row)

 column_name | data_type | is_nullable
-------------+-----------+-------------
 id          | integer   | YES
 name        | text      | YES
(2 rows)
```

**常见误区**
- 沿用在 MySQL 中学到的习惯，随手就写 `varchar(255)`。在 PostgreSQL 中，`text` 和 `varchar(n)` 的性能基本相同。除非确实要限制长度，否则用 `text` 即可。
- 忘记给必须有值的列加上 `NOT NULL`。以后虽然还能补上，但一开始就设好更省事。
- 用 `user`、`order` 或 `select` 作列名。这些都是保留字。可以换个名字（如 `user_id`、`placed_at`），也可以加双引号（如 `"user"`），不过后者每次引用时都要加引号。

**提示** 常用且值得记住的列类型有 `integer`（32 位）、`bigint`（64 位）、`text`、`boolean`、`date`、`timestamp with time zone`（记录具体时刻时通常优先于 `timestamp`）、表示精确小数的 `numeric(p,s)`，以及用作无业务含义标识符的 `uuid`。本书会分别介绍这些类型。

**动手练习** 给表增加第三列，例如 `price numeric(10,2)`，再运行一次脚本。然后把 `integer` 改成 `bigint`，重新运行。在 psql 交互会话中用 `\d fruits` 查看表结构。

示例脚本 [create-table.sql](../source/create-table.sql)

下一章 [列类型与约束](17-column-types-and-constraints.md)

[返回目录](../README.md)
