# PostgreSQL 实例教程：UUID 与 JSONB

本章介绍 PostgreSQL 中两种常用的进阶类型。`uuid` 用于存储不直接透露业务含义的全局唯一标识符，`jsonb` 以二进制形式存储 JSON，支持索引和查询。如果需要难以猜测、可由客户端生成或跨系统唯一的编号，随机 UUID 是替代自增整数的常见选择。借助 `jsonb`，PostgreSQL 在处理半结构化数据时也能与文档数据库竞争。

**本章要点**
- 用 `gen_random_uuid()` 生成 UUID
- 用 `jsonb` 存储和查询 JSON
- 区分 `->`、`->>`、`#>`、`#>>` 运算符及其返回类型
- 用 `@>` 判断包含关系，了解它如何利用 GIN 索引
- 区分 `json` 和 `jsonb`

```sql
-- 生成 UUID（从 PostgreSQL 13 起内置）
SELECT gen_random_uuid() AS id;

-- jsonb 字面量
SELECT '{"name": "Alice", "age": 30, "tags": ["admin", "beta"]}'::jsonb AS j;

-- -> 返回 jsonb，保留 JSON 类型，->> 返回文本
SELECT '{"name": "Alice"}'::jsonb -> 'name'  AS as_jsonb,
       '{"name": "Alice"}'::jsonb ->> 'name' AS as_text;

-- JSON 数组的下标从 0 开始
SELECT '["a", "b", "c"]'::jsonb -> 1 AS second;

-- 路径运算符 #> 返回 jsonb，#>> 返回文本
SELECT '{"user": {"address": {"city": "Paris"}}}'::jsonb #>> '{user, address, city}' AS city;

-- 用 @> 判断左侧是否包含右侧
SELECT '{"name": "Alice", "age": 30}'::jsonb @> '{"name": "Alice"}'::jsonb AS contains_alice;

-- 查询实际表中的 jsonb 列
DROP TABLE IF EXISTS docs_example;
CREATE TABLE docs_example (id integer PRIMARY KEY, data jsonb);
INSERT INTO docs_example VALUES
  (1, '{"name": "Alice", "tags": ["admin"]}'),
  (2, '{"name": "Bob",   "tags": ["beta"]}');

SELECT id, data ->> 'name' AS name
FROM docs_example
WHERE data @> '{"tags": ["admin"]}';
```

`gen_random_uuid()` 生成随机的第 4 版 UUID。从 PostgreSQL 13 起，这个函数已内置，无需安装 `pgcrypto` 扩展。如果需要按时间排序的编号，可以考虑 UUIDv7（本教程使用的 PostgreSQL 17 需要借助其他实现来生成），或直接使用带 `IDENTITY` 属性的 `bigint` 列。

存储 JSON 时，建议优先选择 `jsonb`。`json` 原样存储输入文本，包括空白字符和键的顺序。`jsonb` 则先解析并规范化数据，再以二进制形式存储。`jsonb` 便于建立索引和高效查询，适合绝大多数应用。只有需要原样保留输入文本时，才考虑普通的 `json`。

对 `jsonb` 使用 `->`，提取结果仍是 `jsonb`。`->>` 返回 `text`，会去掉 JSON 字符串外层的引号。`#>` 和 `#>>` 接收一条路径，也就是由键或下标组成的数组。`@>` 表示“包含”，用于判断左值是否包含右值，是 JSON 查询的基础运算符之一。

运行示例：

```bash
$ psql -f source/uuid-jsonb.sql postgres
                  id
--------------------------------------
 xxxxxxxx-xxxx-4xxx-xxxx-xxxxxxxxxxxx
(1 row)
 ...
 contains_alice
----------------
 t
(1 row)
 ...
```

**常见误区**
- 把 `data -> 'name'` 与字符串比较时，可以写成 `data -> 'name' = '"Alice"'`（注意 JSON 字符串的双引号），不过通常用 `data ->> 'name' = 'Alice'` 更直接。
- 忘记建索引时，在 `jsonb` 列上筛选可能需要扫描全表。执行 `CREATE INDEX ON docs_example USING gin (data);`，就能让使用 `@>` 等运算符的查询有机会利用索引。
- 更新 `jsonb` 内容时，`UPDATE t SET data = data || '{"k": "v"}'::jsonb` 可以添加或替换顶层键。要修改嵌套路径上的值，可以用 `jsonb_set`。
- `jsonb` 很灵活，内部结构也容易逐渐变得不一致。应记录预期的数据结构，并在应用层或通过 `CHECK` 约束验证它。

**提示** 可以只给经常查询的 JSON 字段建索引。如果只查询某条路径，就不必给整列 `data` 建 GIN 索引。例如 `CREATE INDEX ON docs_example ((data ->> 'name'));` 会建立一个紧凑的 B 树表达式索引，适合快速做精确匹配。

**动手练习** 用 `->>` 以文本形式提取姓名，运行 `SELECT '{"name": "Alice"}'::jsonb ->> 'name';`。插入一行包含嵌套数据的记录，用 `#>>` 查询嵌套字段。然后为 `data` 建立 GIN 索引，用 `@>` 查询包含指定内容的记录。

示例脚本 [uuid-jsonb.sql](../source/uuid-jsonb.sql)

下一章 [数组与枚举类型](15-arrays-and-enum.md)

[返回目录](../README.md)
