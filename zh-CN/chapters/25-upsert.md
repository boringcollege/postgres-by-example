# PostgreSQL 实例教程：处理插入冲突（UPSERT）

“Upsert”指的是“记录不存在就插入，已存在就更新”。在 PostgreSQL 中，可以写成 `INSERT ... ON CONFLICT ... DO UPDATE`，也可以用 `DO NOTHING` 跳过冲突行。这是生产代码中非常常见的原子操作，能避免先查再写引起的竞态条件。以前应用常常要先 `SELECT`，再尝试 `INSERT`，冲突后又得 `UPDATE`。这种做法开销大，并发时还容易出错。

**本章要点**
- 用 `INSERT ... ON CONFLICT DO NOTHING` 跳过重复行
- 用 `INSERT ... ON CONFLICT (col) DO UPDATE SET ...` 合并新旧值
- 通过虚拟表 `EXCLUDED` 引用原本打算插入的值
- 用列、约束名或表达式指定冲突目标
- 了解 `RETURNING` 配合 `ON CONFLICT` 使用时何时会返回数据行

```sql
-- 创建带唯一键的表
DROP TABLE IF EXISTS visitors_example;
CREATE TABLE visitors_example (
  email      text PRIMARY KEY,
  name       text NOT NULL,
  visits     integer NOT NULL DEFAULT 1,
  last_seen  timestamptz NOT NULL DEFAULT current_timestamp
);

INSERT INTO visitors_example (email, name) VALUES ('alice@example.com', 'Alice');

-- DO NOTHING 在记录不存在时插入，遇到冲突就直接跳过
INSERT INTO visitors_example (email, name) VALUES ('alice@example.com', 'Alice2')
ON CONFLICT (email) DO NOTHING;

-- DO UPDATE 在冲突时把新值合并到已有行中
INSERT INTO visitors_example (email, name) VALUES ('alice@example.com', 'Alice')
ON CONFLICT (email) DO UPDATE
  SET visits    = visitors_example.visits + 1,
      last_seen = current_timestamp;

-- EXCLUDED 指向 INSERT 原本打算插入的行
INSERT INTO visitors_example (email, name) VALUES ('bob@example.com', 'Bob')
ON CONFLICT (email) DO UPDATE
  SET name = EXCLUDED.name,             -- 使用新名称
      visits = visitors_example.visits + 1
RETURNING *;

-- 也可以处理部分唯一索引或表达式唯一索引上的冲突
-- CREATE UNIQUE INDEX ON visitors_example (lower(email));
-- INSERT ... ON CONFLICT ((lower(email))) DO UPDATE ...

SELECT * FROM visitors_example ORDER BY email;
```

`ON CONFLICT` 后括号中的内容称为冲突目标，告诉 PostgreSQL 应根据哪个唯一约束或索引来判断冲突。`(email)` 匹配 `email` 上的唯一键。也可以直接写约束名，例如 `ON CONFLICT ON CONSTRAINT visitors_pkey DO UPDATE ...`。对于表达式索引，要写出对应的表达式，如 `ON CONFLICT ((lower(email)))`。对于部分索引，还要注意匹配索引的筛选条件。

虚拟表 `EXCLUDED` 代表 `INSERT` 原本打算插入的行，`visitors_example`（或你使用的实际表名）则代表已有行。利用它们可以递增计数（`SET visits = visitors_example.visits + 1`），也可以合并新旧值（`SET name = COALESCE(EXCLUDED.name, visitors_example.name)`）等。

`RETURNING` 配合 `ON CONFLICT DO UPDATE` 使用时，会返回实际插入或更新的每一行。配合 `DO NOTHING` 时，*只会*返回真正插入的行，跳过的冲突行不会返回。

运行示例：

```bash
$ psql -f source/upsert.sql postgres
DROP TABLE
CREATE TABLE
INSERT 0 1
INSERT 0 0       -- DO NOTHING 跳过了重复行
INSERT 0 1       -- DO UPDATE 合并了新旧值
INSERT 0 1
       email       | name  | visits |           last_seen
-------------------+-------+--------+-------------------------------
 bob@example.com   | Bob   |      1 | 2024-xx-xx xx:xx:xx.xxxxxx+00
(1 row)

       email       | name  | visits |           last_seen
-------------------+-------+--------+-------------------------------
 alice@example.com | Alice |      2 | 2024-xx-xx xx:xx:xx.xxxxxx+00
 bob@example.com   | Bob   |      1 | 2024-xx-xx xx:xx:xx.xxxxxx+00
(2 rows)
```

**常见误区**
- 指定冲突目标时，必须有相匹配的唯一约束或索引。否则 PostgreSQL 无法判断哪些行会发生冲突，就会报错。
- 冲突目标必须能匹配现有的约束或索引。例如，只有在 `lower(email)` 上建了唯一*表达式索引*，`ON CONFLICT (lower(email))` 才能生效。
- 只有在确实允许“能插入就插入，插不进去就跳过”时才用 `DO NOTHING`。如果你原本认为一定能插入，静默跳过可能会掩盖真正的错误。
- `DO NOTHING` 跳过的行不会出现在 `RETURNING` 的结果中。如果无论记录是否已存在都需要返回它，可以用 `DO UPDATE` 并让 `SET` 写回原值，例如 `SET email = EXCLUDED.email`。注意，即使值没变，这仍然是一次更新。

**提示** 从 PostgreSQL 15 起，还可以使用符合 SQL 标准的 `MERGE` 语句。它支持多个匹配或未匹配分支，更灵活，写法也更长。简单的插入或更新操作仍然适合用 `INSERT ... ON CONFLICT`。

**动手练习** 把第二条插入语句（`DO NOTHING`）运行两次，Alice 的访问次数应该保持不变。再把第三条（`DO UPDATE`）运行两次，每次都应该增加一次访问。给这两条语句分别加上 `RETURNING *`，看看哪些会返回数据行。

示例脚本 [upsert.sql](../source/upsert.sql)

下一章 [用 UPDATE 更新数据](26-update.md)

[返回目录](../README.md)
