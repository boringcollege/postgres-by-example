# PostgreSQL 实例教程：用 ALTER TABLE 修改表，用 DROP 删除对象

表结构会随着业务变化。用 `ALTER TABLE` 可以给现有表添加或删除列、重命名列或表、添加或删除约束，也可以更改列的类型或默认值。`DROP TABLE` 会删除表及其中的所有行。PostgreSQL 支持在事务中修改表结构。`ALTER TABLE` 失败时，修改会回滚。你还可以把多条 `ALTER` 语句放进 `BEGIN ... COMMIT`，让它们要么一起生效，要么全部回滚。

**本章要点**
- 添加、重命名和删除列
- 添加和删除约束
- 用 `USING` 转换列的数据类型
- 重命名表
- 了解常见表结构变更会加什么锁、是否要重写表

```sql
-- 添加列（ADD COLUMN），新列排在末尾
ALTER TABLE products ADD COLUMN description text;

-- 添加带默认值的列（从 PG 11 起，常量默认值的开销很小）
ALTER TABLE products ADD COLUMN sku text NOT NULL DEFAULT '';

-- 重命名列
ALTER TABLE products RENAME COLUMN description TO short_desc;

-- 更改列类型（需要显式转换时用 USING）
ALTER TABLE products ALTER COLUMN sku TYPE varchar(40);

-- 给现有表添加约束
ALTER TABLE products ADD CONSTRAINT sku_format CHECK (sku ~ '^[A-Z0-9-]*$');

-- 删除列
ALTER TABLE products DROP COLUMN short_desc;

-- 重命名表，再改回原名
ALTER TABLE products RENAME TO products_old;
ALTER TABLE products_old RENAME TO products;

-- DROP TABLE 会删除表和所有数据
-- 此处将语句注释掉，以便后续章节继续使用 products
-- DROP TABLE products;

SELECT tablename FROM pg_tables WHERE tablename = 'products';
```

每条 `ALTER TABLE` 语句都具有事务性。一条语句还可以完成多项操作，例如 `ALTER TABLE t ADD COLUMN a int, ADD COLUMN b text, DROP COLUMN c;`。合并操作能减少反复访问同一张表的开销，通常会更快。

有两种操作的开销特别值得留意。

- **新增不带默认值或使用常量默认值的列很快。** PostgreSQL 只需记录新列的元数据。
- **更改列类型可能需要重写整张表。** 例如，把整数列改为 `bigint` 时，`ALTER COLUMN x TYPE bigint` 需要读出并重写每一行。在大表上，这可能耗时数小时，全程还会持有排他锁。生产环境要提前规划，可考虑 `pg_repack` 等工具，或分阶段操作，先建新列，再回填数据，最后切换列。

`ALTER TABLE ... ALTER COLUMN col TYPE new_type USING expr` 允许你指定转换现有值的方法，例如 `ALTER COLUMN price TYPE numeric(12,2) USING price::numeric(12,2)`。

运行示例：

```bash
$ psql -f source/alter-table-and-drop.sql postgres
ALTER TABLE
ALTER TABLE
ALTER TABLE
ALTER TABLE
ALTER TABLE
ALTER TABLE
ALTER TABLE
ALTER TABLE
 tablename
-----------
 products
(1 row)
```

**常见误区**
- 给已有列加 `NOT NULL` 时，列中不能再有 NULL。数据库要持有 `ACCESS EXCLUSIVE` 锁来完成验证。先回填数据，再执行 `SET NOT NULL`。从 PostgreSQL 12 起，若已有能证明该列非空的有效 `CHECK` 约束，`ALTER COLUMN x SET NOT NULL` 就能更快完成。
- 删除列不会立即回收磁盘空间，数据库只会把这列标记为已删除。要回收空间，可以运行 `VACUUM FULL`（开销较大）或重建表。
- 重命名列可能影响依赖它的视图、函数和应用代码，改名前应先搜索相关引用。
- 对 `ENUM` 执行 `ALTER TYPE` 可以添加枚举值，但不能直接删除枚举值。

**提示** 不停机修改表结构时，通常先添加新列，分批回填数据，让应用同时写入新旧两列，再切换到读取新列，最后删除旧列。Liquibase、Flyway 或 `pg_repack` 等工具能帮上忙。数据库负责加锁，你负责安排每一步的时机。

**动手练习** 先用 `ALTER TABLE products ADD COLUMN notes text;` 加回一列，然后用 `ALTER TABLE products RENAME COLUMN notes TO remarks;` 改名，最后用 `ALTER TABLE products DROP COLUMN remarks;` 删除。在 psql 中用 `\d products` 查看表结构。

示例脚本 [alter-table-and-drop.sql](../source/alter-table-and-drop.sql)

下一章 [主键与唯一约束](19-primary-keys-and-unique.md)

[返回目录](../README.md)
