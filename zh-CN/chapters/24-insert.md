# PostgreSQL 实例教程：用 INSERT 插入数据

`INSERT` 向表中添加数据行，基本写法是 `INSERT INTO table (columns) VALUES (values)`。你可以插入一行，用一条语句插入多行，也可以插入 `SELECT` 的查询结果。批量写入时，用一条 `INSERT ... VALUES (...), (...), ...` 比单独执行几千条语句快得多，因为逐条执行往往需要为每条语句单独进行网络往返并生成执行计划。

**本章要点**
- 用 `INSERT` 插入一行或多行
- 理解为什么通常应明确写出列名
- 插入查询结果（`INSERT INTO ... SELECT`）
- 使用 `DEFAULT` 和省略列名时的默认值
- 读懂 `INSERT 0 5` 这样的状态信息

```sql
-- 每次插入一行（写法最直观，应用代码中通常够用）
INSERT INTO fruits (id, name) VALUES (1, 'apple');
INSERT INTO fruits (id, name) VALUES (2, 'banana');
INSERT INTO fruits (id, name) VALUES (3, 'cherry');

-- 一条语句插入多行（批量加载时快得多）
INSERT INTO fruits (id, name) VALUES
  (4, 'date'),
  (5, 'elderberry');

-- 用 INSERT ... SELECT 插入另一条查询返回的行
-- 这里用序列生成函数，以免与刚才插入的水果重复
INSERT INTO fruits (id, name)
SELECT n + 100, 'fruit_' || n
FROM generate_series(1, 3) AS n;

-- 核对行数
SELECT count(*) AS row_count FROM fruits;
```

先执行 `create-table.sql` 建表，再运行本脚本。前三条语句各插入一行，第四条插入两行，第五条插入 `generate_series` 生成的三行。psql 返回的 `INSERT 0 5` 表示插入了 5 行。第一个数字是旧版为 OID 保留的位置，现在为 0，可以忽略。第二个数字才是受影响的行数。

为什么要列出列名？一是表结构发生变化时，不写列名的 `INSERT INTO fruits VALUES (...)` 可能出错，而 `INSERT INTO fruits (id, name) VALUES (...)` 在新增有默认值或可为空的列后仍能正常工作。二是明确写出列名，读代码的人一眼就能看懂每个值要填到哪一列，无须猜测位置。

从 CSV 等文件批量加载数据时，优先使用后面会介绍的 `COPY`，它通常比 `INSERT` 快得多。应用代码中可以把多行合并为一条 `INSERT` 语句，或使用驱动程序提供的预备语句。

运行示例：

```bash
$ psql -f source/insert.sql postgres
INSERT 0 1
INSERT 0 1
INSERT 0 1
INSERT 0 2
INSERT 0 3
 row_count
-----------
         8
(1 row)
```

**常见误区**
- 表中已有数据时重复运行脚本，如果已经加了主键或唯一约束，就可能违反约束。根据需要，可以在练习库中删表重建、用 `TRUNCATE` 清空表，或用下一章介绍的 `INSERT ... ON CONFLICT` 处理冲突。
- 按位置插入时，列顺序写错可能悄悄把数据写乱。只要类型兼容，数据库就会把值写入错误的列。请明确列出列名。
- 插入时间戳时弄错时区，是生产环境中“时间差了 8 小时”的常见原因。可使用 `timestamptz` 并明确输入时区，让 PostgreSQL 处理转换。

**提示** `INSERT INTO t DEFAULT VALUES;` 会完全按各列的默认值插入一行。所有列都有 `DEFAULT` 时很方便，例如 `id` 来自序列，`created_at` 来自 `now()`。

**动手练习** 再加一行 `(6, 'fig')` 并重新运行文件。如果给 `id` 加了唯一约束，重复插入就会失败，下一章将介绍如何解决。再试试 `INSERT INTO fruits (id, name) SELECT n, 'gen_' || n FROM generate_series(200, 205) n;`，观察如何用查询结果插入数据。

示例脚本 [insert.sql](../source/insert.sql)

下一章 [处理插入冲突（UPSERT）](25-upsert.md)

[返回目录](../README.md)
