# PostgreSQL 实例教程：主键与唯一约束

*主键*唯一标识一行。每张表都应该有主键，这样索引、连接、外键和应用代码就能用稳定的标识找到这行数据。一张表最多有一个主键，这个主键可以由多列组成。`UNIQUE` 则是更通用的防重复约束。一张表可以有多个 `UNIQUE` 约束，涉及的列也可以允许空值。

**本章要点**
- 区分 `PRIMARY KEY` 和 `UNIQUE`
- 区分单列主键与复合主键（多列主键）
- 比较代理键（自动生成的 `id`）与自然键（如电子邮箱地址）
- 了解 `UNIQUE` 如何处理 `NULL`（默认各个 NULL 互不相同，除非指定 `NULLS NOT DISTINCT`）
- 查看主键或唯一约束自动创建的索引

```sql
DROP TABLE IF EXISTS users_example;

-- 在列定义中声明主键和唯一约束
CREATE TABLE users_example (
  id    integer PRIMARY KEY,
  email text UNIQUE NOT NULL,
  name  text NOT NULL
);

INSERT INTO users_example (id, email, name) VALUES
  (1, 'alice@example.com', 'Alice'),
  (2, 'bob@example.com',   'Bob');

SELECT * FROM users_example ORDER BY id;

-- 由两列组成的复合主键
DROP TABLE IF EXISTS enrollments_example;
CREATE TABLE enrollments_example (
  student_id integer,
  course_id  integer,
  enrolled_at timestamptz NOT NULL DEFAULT current_timestamp,
  PRIMARY KEY (student_id, course_id)
);

INSERT INTO enrollments_example (student_id, course_id) VALUES (1, 100), (1, 200), (2, 100);
SELECT * FROM enrollments_example ORDER BY student_id, course_id;

-- 查看约束自动创建的索引
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename IN ('users_example', 'enrollments_example')
ORDER BY indexname;
```

主键同时具备 `NOT NULL` 和 `UNIQUE` 两项约束，还会创建 B 树索引。PostgreSQL 可以利用主键索引执行连接和 `WHERE id = ?` 这样的查找。外键也常用主键来标识引用的行。设计表时，建议为每张表设置主键。

`UNIQUE` 更灵活。同一张表可以有多个唯一约束，例如 `UNIQUE (email)` 和 `UNIQUE (handle)`。唯一约束允许空值，默认把每个 NULL 都视为与其他 NULL 不同，所以同一个唯一列里可以出现多个 `NULL`。从 PostgreSQL 15 起，如果想把多个 NULL 视为重复，可以使用 `UNIQUE NULLS NOT DISTINCT`。

复合主键（`PRIMARY KEY (a, b)`）常用于表示多对多关系的*关联表*。例如，一名学生可以选多门课，一门课可以有多名学生，但学生和课程的组合必须唯一。

运行示例：

```bash
$ psql -f source/primary-keys-and-unique.sql postgres
DROP TABLE
CREATE TABLE
INSERT 0 2
 id |       email       | name
----+-------------------+-------
  1 | alice@example.com | Alice
  2 | bob@example.com   | Bob
(2 rows)
 ...
```

**常见误区**
- 允许空值的 `UNIQUE` 列默认不把两个 NULL 视为重复。如果业务要求“可以不填，填了就必须唯一”，默认行为就够了，也可以用部分唯一索引 `CREATE UNIQUE INDEX ON t (col) WHERE col IS NOT NULL` 只约束非空值。如果要求 NULL 也只能出现一次，请用 `UNIQUE NULLS NOT DISTINCT`（PG 15 及以上）。
- 用 `email` 这样的自然键作主键看起来简洁，但用户可能更换邮箱地址。通常用代理键 `id` 作主键，再加 `UNIQUE (email)` 更稳妥。
- 复合主键会影响外键设计。子表要引用由两列组成的主键，就得同时保存这两列。给父表加一个代理键 `id` 往往更简单。
- `PRIMARY KEY` 和 `UNIQUE` 都会自动创建索引，无须再给相同的列建一份相同的 B 树索引。

**提示** 如果预计表的规模会超过几百万行，可以考虑一开始就用 `bigint`（或 `IDENTITY ... AS bigint`）作主键。日后从 `integer` 迁移到 `bigint` 比较麻烦，拿不准时可以预留增长空间。

**动手练习** 用 `INSERT INTO users_example (id, email, name) VALUES (1, 'x@example.com', 'X');` 尝试插入重复主键，观察主键约束如何拒绝它。再试试 `INSERT ... VALUES (3, 'alice@example.com', 'Alice2');`，这次会违反邮箱的唯一约束。然后在 psql 中运行 `\d users_example` 查看索引和约束。

示例脚本 [primary-keys-and-unique.sql](../source/primary-keys-and-unique.sql)

下一章 [外键与 REFERENCES](20-foreign-keys.md)

[返回目录](../README.md)
