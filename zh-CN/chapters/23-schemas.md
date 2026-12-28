# PostgreSQL 实例教程：模式与 search_path

PostgreSQL 中的*模式*（schema）是数据库内部的命名空间，用来把表、视图、函数、序列和类型等对象归在同一个名称下。新建的数据库默认有一个 `public` 模式，生产环境中常常会用到多个模式。用模式可以组织大型项目、在同一个数据库中容纳多个租户，或把扩展对象和应用对象分开。理解 `search_path`，就能明白 PostgreSQL 如何查找没有写明模式名的对象。

**本章要点**
- 创建和删除模式
- 掌握 `schema.table` 这样的限定名写法
- 理解 `search_path` 与名称解析的关系
- 为角色和数据库分别设置默认 `search_path`
- 了解常见的模式划分方式，如建立 `app` 模式、按租户划分模式或单独存放扩展

```sql
-- 创建一个模式，并在其中建表
CREATE SCHEMA IF NOT EXISTS app;

DROP TABLE IF EXISTS app.events_example;
CREATE TABLE app.events_example (
  id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  kind text NOT NULL,
  at   timestamptz NOT NULL DEFAULT current_timestamp
);

INSERT INTO app.events_example (kind) VALUES ('login'), ('logout');

-- 比较带模式名和不带模式名的访问方式
SELECT * FROM app.events_example ORDER BY id;

-- 将 app 加入搜索路径，省去每次都写模式名前缀的麻烦
SET search_path TO app, public;
SELECT * FROM events_example ORDER BY id;   -- 解析为 app.events_example

-- 查看当前搜索路径
SHOW search_path;

-- 列出各模式及其中的表
SELECT schemaname, tablename
FROM pg_tables
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY schemaname, tablename
LIMIT 10;

-- 将搜索路径改回 public
SET search_path TO public;
```

执行 `SELECT * FROM events` 时，PostgreSQL 会按 `search_path` 列出的顺序逐个查找模式，使用第一个匹配的对象。默认的 `search_path` 是 `"$user", public`，即先在与当前用户同名的模式中查找，再查找 `public`。如果用户同名模式中有这张表，就会优先选用它。

可以为当前会话（`SET search_path TO ...`）、某个角色（`ALTER ROLE alice SET search_path TO ...`）或某个数据库（`ALTER DATABASE app_db SET search_path TO ...`）设置 `search_path`。后两种设置在重新连接后依然有效。

划分模式能把 `postgis`、`pg_trgm` 等扩展的对象放到 `public` 以外的地方，还能为每个租户提供独立的命名空间，或按用途把表归到 `audit.*`、`app.*`、`staging.*` 等组中。

运行示例：

```bash
$ psql -f source/schemas.sql postgres
CREATE SCHEMA
DROP TABLE
CREATE TABLE
INSERT 0 2
 id |  kind  |              at
----+--------+-------------------------------
  1 | login  | 2024-xx-xx xx:xx:xx.xxxxxx+00
  2 | logout | 2024-xx-xx xx:xx:xx.xxxxxx+00
(2 rows)
 ...
 search_path
-------------
 app, public
(1 row)
 ...
```

**常见误区**
- 忘记为函数设置 `search_path`。`SECURITY DEFINER` 函数以函数所有者的权限执行，如果沿用调用者的搜索路径，就可能选中不可信模式中的同名对象。应显式设置搜索路径，例如 `CREATE FUNCTION ... SET search_path = pg_catalog, public, pg_temp ...`。只有在不受信任的用户无权向 `public` 写入对象时，才能把它列为可信模式，并应将 `pg_temp` 显式放在路径末尾。详见 [PostgreSQL 17 官方文档](https://www.postgresql.org/docs/17/sql-createfunction.html#SQL-CREATEFUNCTION-SECURITY)。
- 把扩展都装在 `public` 中。许多扩展默认将对象安装在当前模式中。很多团队会执行 `CREATE SCHEMA extensions; ALTER ROLE ... SET search_path = "$user", public, extensions;`，然后把扩展装进专用模式。
- 删除仍有依赖对象的模式会失败。`DROP SCHEMA name CASCADE` 会连同模式内的对象和其他依赖对象一起删除。提交后无法直接撤销，务必先核对影响范围。
- 忘记 `\dt` 默认只显示当前搜索路径上可见的表。用 `\dt *.*` 可以查看所有模式的表。

**提示** 在租户数量较少（几十到几百个）时，每个租户一个模式是可行的。随着系统目录膨胀，维护会越来越麻烦。规模更大时，常用行级隔离，即用 `tenant_id` 列配合 `ROW SECURITY` 策略。

**动手练习** 在 psql 交互会话中依次运行 `SHOW search_path;`、`SET search_path TO app, public;` 和 `\dt`。在两个模式中各建一张同名表，看看查询会选中哪一张。最后用 `DROP SCHEMA app CASCADE;` 删除示例模式。提交后无法直接撤销，请确认这是练习专用的模式。

示例脚本 [schemas.sql](../source/schemas.sql)

下一章 [用 INSERT 插入数据](24-insert.md)

[返回目录](../README.md)
