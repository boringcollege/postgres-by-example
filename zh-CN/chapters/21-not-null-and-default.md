# PostgreSQL 实例教程：非空约束与默认值

`NOT NULL` 和 `DEFAULT` 是两条很实用的列级规则。`NOT NULL` 规定该列必须有值，执行 `INSERT` 和 `UPDATE` 后都不能留下空值。插入时如果省略该列，`DEFAULT expr` 就会提供默认值。两者结合，表中的数据更容易理解。例如，列有 `NOT NULL` 约束，应用读取该列时就不必再写 `IF column IS NULL`。

**本章要点**
- 用 `NOT NULL` 要求必填
- 用 `DEFAULT expr` 提供默认值
- 比较易变表达式与常量作为默认值时在大表上的开销
- 组合使用 `NOT NULL` 和 `DEFAULT`，保证列始终有值
- 事后删除或更改默认值

```sql
DROP TABLE IF EXISTS tasks_example;

CREATE TABLE tasks_example (
  id          integer PRIMARY KEY,
  title       text NOT NULL,
  done        boolean NOT NULL DEFAULT false,
  priority    integer NOT NULL DEFAULT 3 CHECK (priority BETWEEN 1 AND 5),
  due_at      timestamptz,                              -- 允许空值
  created_at  timestamptz NOT NULL DEFAULT current_timestamp
);

-- 用默认值填充 done、priority 和 created_at
INSERT INTO tasks_example (id, title) VALUES (1, 'Learn SQL');

-- 显式指定的值会覆盖默认值
INSERT INTO tasks_example (id, title, done, priority, due_at)
VALUES (2, 'Ship lesson', true, 1, current_timestamp + interval '1 day');

SELECT * FROM tasks_example ORDER BY id;

-- 事后删除或更改默认值
ALTER TABLE tasks_example ALTER COLUMN priority SET DEFAULT 1;
ALTER TABLE tasks_example ALTER COLUMN priority DROP DEFAULT;
ALTER TABLE tasks_example ALTER COLUMN priority SET DEFAULT 3;

-- 添加 NOT NULL 约束前，列中不能有任何 NULL
-- ALTER TABLE tasks_example ALTER COLUMN due_at SET NOT NULL;  -- 只要有一行的 due_at 为 NULL 就会失败
```

`NOT NULL` 开销很小，却能避免一整类错误，例如忘记判断空值、聚合结果不正确，以及连接结果与预期不符。只要业务逻辑保证某列一定有值，就应给它加上 `NOT NULL`。

插入新行时才会计算 `DEFAULT` 表达式的值。使用 `DEFAULT current_timestamp` 时，每个使用默认值的新行都会得到当前事务的开始时间。使用 `DEFAULT gen_random_uuid()` 时，每行都会得到一个新的 UUID。

给现有表新增带*常量*默认值（如 `DEFAULT 0`、`DEFAULT 'pending'`）的列很快。从 PostgreSQL 11 起，数据库把这类默认值保存在元数据中，无须重写表。`current_timestamp` 这类稳定表达式也能享受这项优化。若默认值是 `random()` 这样的*易变*表达式，就需要为每个已有行分别计算，仍然要重写表。

运行示例：

```bash
$ psql -f source/not-null-and-default.sql postgres
DROP TABLE
CREATE TABLE
INSERT 0 1
INSERT 0 1
 id |    title    | done | priority | due_at | created_at
----+-------------+------+----------+--------+-------------
  1 | Learn SQL   | f    |        3 |        | 2024-xx-xx
  2 | Ship lesson | t    |        1 | 2024-xx-xx | 2024-xx-xx
(2 rows)
 ...
```

**常见误区**
- 用 `''`（空字符串）表示缺失值时，要统一约定。大多数团队用 `NULL` 表示“没有值”，用 `''` 表示“有意留空”。混用两者会让查询频频遗漏数据。
- 误以为 `UPDATE` 时也会自动应用默认值。省略列时自动填充默认值是 `INSERT` 的行为。要恢复默认值，请显式写出 `UPDATE t SET col = DEFAULT WHERE ...`。
- 给仍含 NULL 的列添加 `NOT NULL` 会失败。应先回填空值，再执行 `SET NOT NULL`。
- 所有列都有默认值时，可以用 `INSERT INTO t DEFAULT VALUES` 让数据库填好整行。

**提示** 常见做法是同时定义 `created_at timestamptz NOT NULL DEFAULT current_timestamp` 和 `updated_at timestamptz NOT NULL DEFAULT current_timestamp`。`created_at` 在 `INSERT` 时设置，以后通常保持不变。要让 `updated_at` 在每次 `UPDATE` 时自动刷新，可以使用后面会介绍的触发器。

**动手练习** 试试 `INSERT INTO tasks_example (id) VALUES (3);`，`title` 列的 `NOT NULL` 约束应该会拒绝它。再执行 `INSERT INTO tasks_example (id, title, priority) VALUES (3, 'X', 9);`，看看 `CHECK` 如何拒绝超出范围的优先级。

示例脚本 [not-null-and-default.sql](../source/not-null-and-default.sql)

下一章 [标识列与序列](22-identity-and-sequences.md)

[返回目录](../README.md)
