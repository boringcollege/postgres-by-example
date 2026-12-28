# PostgreSQL 实例教程：数组与枚举类型

另外两种值得尽早了解的 PostgreSQL 类型是数组和枚举。数组让一列能存储一组有序的同类型值。对于范围很小的一对多关系，例如文章的标签或用户的角色名称，如果单独建表显得过于复杂，数组可能很合适。`ENUM` 把一列的取值限定在预先命名的一组值中，由数据库强制检查，存储也很紧凑。这两种类型的具体用法有 PostgreSQL 自身的特点，数据库对它们支持完善，实际应用中也很常见。

**本章要点**
- 声明和查询数组列
- 使用数组字面量、下标（默认从 1 开始）及常用函数
- 对数组使用 `ANY` 和 `ALL`
- 定义和使用 `ENUM` 类型
- 判断何时适合使用数组或枚举，何时应该单独建表

```sql
-- 在类型名后加 [] 即可声明对应的数组类型
DROP TABLE IF EXISTS posts_example;
CREATE TABLE posts_example (
  id   integer PRIMARY KEY,
  title text,
  tags  text[]                  -- 文本数组
);

INSERT INTO posts_example VALUES
  (1, 'Hello', ARRAY['intro', 'meta']),
  (2, 'SQL tips', '{tips, postgres}'),   -- 字面量简写
  (3, 'Untagged', ARRAY[]::text[]);

-- 按下标取值（默认从 1 开始）并查看长度
SELECT id, title, tags[1] AS first_tag, array_length(tags, 1) AS tag_count
FROM posts_example
ORDER BY id;

-- 只要数组中有任一元素等于 'tips'，ANY 条件就成立
SELECT id, title FROM posts_example WHERE 'tips' = ANY(tags);

-- 用 @> 判断左侧数组是否包含右侧数组的所有元素
SELECT id, title FROM posts_example WHERE tags @> ARRAY['postgres'];

-- ENUM 枚举类型只允许使用预先定义的一组值
DROP TABLE IF EXISTS tickets_example;
DROP TYPE  IF EXISTS ticket_status;
CREATE TYPE ticket_status AS ENUM ('open', 'in_progress', 'closed');

CREATE TABLE tickets_example (
  id     integer PRIMARY KEY,
  title  text,
  status ticket_status NOT NULL DEFAULT 'open'
);
INSERT INTO tickets_example (id, title, status) VALUES (1, 'Bug 1', 'open'), (2, 'Bug 2', 'closed');

SELECT * FROM tickets_example ORDER BY id;
```

PostgreSQL 原生支持数组。可以给数组建索引，在 `WHERE` 条件中使用数组，用 `ARRAY[]` 构造数组，用 `unnest()` 将它展开成多行，还可以用 `@>`、`<@` 判断包含关系，用 `&&` 判断是否存在重叠。数组通常紧凑地存放在行内，特别大的数组则可以通过 TOAST 存储。

最需要记住的是，**数组下标默认从 1 开始**，所以 `tags[1]` 是第一个元素。`'{a, b, c}'` 是字符串形式的数组字面量简写，`ARRAY['a', 'b', 'c']` 是数组构造器。在需要文本数组的地方，两者得到的值相同。

如果允许的取值数量少、范围明确，并希望数据库强制检查，就很适合用 `ENUM`，例如 `'open' | 'in_progress' | 'closed'` 或 `'small' | 'medium' | 'large'`。无论标签多长，每个枚举值都占 4 字节。枚举按**声明顺序**排序，不受字母顺序影响。对于自然顺序是 `'open' < 'in_progress' < 'closed'` 的状态流转，这一点尤其有用。

运行示例：

```bash
$ psql -f source/arrays-and-enum.sql postgres
DROP TABLE
CREATE TABLE
INSERT 0 3
 id |  title   | first_tag | tag_count
----+----------+-----------+-----------
  1 | Hello    | intro     |         2
  2 | SQL tips | tips      |         2
  3 | Untagged |           |
(3 rows)
 ...
```

**常见误区**
- 习惯了下标从 0 开始的开发者很容易出错。在本例中，`tags[0]` 返回 `NULL`，不会报错。
- 给枚举增加取值需要使用 `ALTER TYPE`。要**删除**已有取值，通常得重新创建类型。如果允许的取值经常变化，建议用外键关联一张小型对照表。
- 只是想存个列表时，数组看起来很方便。但如果需要单独查询元素、做连接、排序或逐个施加约束，单独建表并用外键关联通常更清晰。只有元素属于行的一部分、无需作为独立实体管理时，才优先考虑数组。
- 要判断数组列中是否有某个元素，不能直接写 `tag = 'x'`。可以写成 `'x' = ANY(tag)` 或 `tag @> ARRAY['x']`。

**提示** 可以用 GIN 为数组建立索引。运行 `CREATE INDEX ON posts_example USING gin (tags);`，就能加速 `tags` 列上的 `@>`、`<@` 和 `&&` 查询。缺少合适的索引时，这些查询通常需要扫描整张表。

**动手练习** 添加一行，使 `tags = ARRAY['intro','postgres','tips']`，再运行 `SELECT id, tag FROM posts_example, unnest(tags) AS tag;`，把每个标签展开为单独一行。用 `ALTER TYPE ticket_status ADD VALUE 'reopened';` 给枚举增加一个新值，并插入一张处于该状态的工单。

示例脚本 [arrays-and-enum.sql](../source/arrays-and-enum.sql)

下一章 [用 CREATE TABLE 建表](16-create-table.md)

[返回目录](../README.md)
