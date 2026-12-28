# PostgreSQL 实例教程：外键与 REFERENCES

*外键*要求本列中的非空值能在被引用表的主键或唯一键中找到。关系数据库靠它保证*引用完整性*。子行不能指向不存在的父行。修改父行时，数据库可以根据你选择的规则，连带更新子行或限制修改。设计多张表之间的引用关系时，应当考虑外键。

**本章要点**
- 用 `REFERENCES` 声明外键
- 为 `ON DELETE` 和 `ON UPDATE` 选择操作，包括 `NO ACTION`、`RESTRICT`、`CASCADE`、`SET NULL` 和 `SET DEFAULT`
- 理解为什么通常值得给外键列建立索引
- 利用 `DEFERRABLE` 约束在事务内批量修改数据
- 在系统目录中查看外键

```sql
-- 父表
DROP TABLE IF EXISTS comments_example;
DROP TABLE IF EXISTS authors_example;

CREATE TABLE authors_example (
  id   integer PRIMARY KEY,
  name text NOT NULL
);

-- 引用父表的子表
CREATE TABLE comments_example (
  id        integer PRIMARY KEY,
  author_id integer NOT NULL REFERENCES authors_example(id) ON DELETE CASCADE,
  body      text NOT NULL,
  parent_id integer REFERENCES comments_example(id) ON DELETE SET NULL  -- 这里引用了本表！
);

-- 为外键列建立索引，避免连接和级联删除时顺序扫描整张表
CREATE INDEX ON comments_example (author_id);
CREATE INDEX ON comments_example (parent_id);

INSERT INTO authors_example VALUES (1, 'Alice'), (2, 'Bob');
INSERT INTO comments_example (id, author_id, body) VALUES
  (1, 1, 'First!'),
  (2, 2, 'Reply'),
  (3, 1, 'Nice');
UPDATE comments_example SET parent_id = 1 WHERE id = 2;

-- 插入会被拒绝，因为编号为 99 的作者不存在
-- INSERT INTO comments_example (id, author_id, body) VALUES (4, 99, 'orphan');

-- 删除 Alice 会级联删除她的评论，Bob 的回复则会把 parent_id 置为 NULL
DELETE FROM authors_example WHERE id = 1;
SELECT * FROM comments_example ORDER BY id;

-- 查看外键
SELECT conname, pg_get_constraintdef(oid) AS def
FROM pg_constraint
WHERE contype = 'f' AND conrelid = 'comments_example'::regclass;
```

用 `REFERENCES other_table(column)` 声明外键。被引用的列必须能唯一标识一行，通常是主键或有唯一约束的列。省略列名时，默认引用主键。本例中的 `REFERENCES authors_example` 等同于 `REFERENCES authors_example(id)`。

删除父行或更新父行的键时，`ON DELETE` 和 `ON UPDATE` 决定如何处理相关的子行。

- `NO ACTION`（默认值）在检查时如果仍有子行引用已不存在的父键，就会报错。通常在语句结束时检查。
- `RESTRICT` 与 `NO ACTION` 相似，但立即检查，不能推迟。
- `CASCADE` 同步删除子行或更新子行的外键。子行从属于父行时适用。
- `SET NULL` 将子表中的外键列设为 NULL，前提是该列允许空值。
- `SET DEFAULT` 将子表中的外键列设为默认值。

执行 `INSERT`、`UPDATE` 或 `DELETE` 时都可能需要检查外键，这会带来开销。但外键是表结构中保障数据正确性的重要手段，避免数据不一致的收益通常远大于检查成本。

运行示例：

```bash
$ psql -f source/foreign-keys.sql postgres
DROP TABLE
DROP TABLE
CREATE TABLE
CREATE TABLE
CREATE INDEX
CREATE INDEX
INSERT 0 2
INSERT 0 3
UPDATE 1
DELETE 1
 id | author_id | body  | parent_id
----+-----------+-------+-----------
  2 |         2 | Reply |
(1 row)
 ...
```

**常见误区**
- 忘记给外键列建索引。删除父行时，PostgreSQL 要检查子行，还可能需要执行级联操作。外键列没有索引时，就可能要顺序扫描整张子表。通常应为外键列建索引。
- 轻易选用 `CASCADE`。在生产环境中，一次删除可能连带删除数百万行。请逐一核查 `ON DELETE CASCADE`，尤其是用户可以直接操作的表。
- 导入相互依赖的多张表时，先导入父表，再导入子表。也可以用 `DEFERRABLE INITIALLY DEFERRED` 把外键检查推迟到提交时，避免逐行检查时因顺序问题报错。
- 外键之间存在循环引用时，可能需要可延迟检查的约束。PostgreSQL 支持这种约束，但设计时最好尽量避免循环依赖。

**提示** `DEFERRABLE INITIALLY DEFERRED` 让约束默认推迟到 `COMMIT` 时检查。也可以用 `SET CONSTRAINTS ALL DEFERRED` 推迟所有可延迟约束的检查。这样，在同一个事务中执行多项相互依赖的修改时，就不必严格按依赖顺序操作。

**动手练习** 试着给不存在的作者添加评论，执行 `INSERT INTO comments_example (id, author_id, body) VALUES (10, 99, 'orphan');`，观察违反外键约束时的报错。然后添加另一位作者和一条对应的评论，再用 `DELETE` 删除这位作者，观察 `ON DELETE CASCADE` 的效果。

示例脚本 [foreign-keys.sql](../source/foreign-keys.sql)

下一章 [非空约束与默认值](21-not-null-and-default.md)

[返回目录](../README.md)
