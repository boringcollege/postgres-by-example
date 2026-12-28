# PostgreSQL 实例教程：用 RETURNING 返回变更结果

`RETURNING` 是 PostgreSQL 的扩展语法，能让 `INSERT`、`UPDATE` 或 `DELETE` 像查询一样返回刚刚操作过的行。要拿到自动生成的 ID、更新后的时间戳或刚删除的值，就无须再向数据库发一次请求。实际项目中经常用到 `RETURNING`。

**本章要点**
- 把 `RETURNING` 用在 `INSERT`、`UPDATE` 和 `DELETE` 中
- 选择返回指定列或用 `RETURNING *` 返回全部列
- 一次调用就取得标识列、默认值等自动生成的数据
- 在公用表表达式（`WITH ... AS (...)`）中使用 `RETURNING`，把多个操作串起来
- 理解为什么通常可以省去“先 `INSERT`，再 `SELECT last_insert_id()`”这类操作

```sql
-- 准备示例表
DROP TABLE IF EXISTS logs_example;
CREATE TABLE logs_example (
  id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  msg  text NOT NULL,
  at   timestamptz NOT NULL DEFAULT current_timestamp
);

-- 用 INSERT ... RETURNING 一次取得自动生成的 id 和时间戳
INSERT INTO logs_example (msg) VALUES ('first') RETURNING id, msg, at;
INSERT INTO logs_example (msg) VALUES ('second'), ('third') RETURNING id;

-- 用 UPDATE ... RETURNING 查看更新后的值
UPDATE logs_example
SET    msg = msg || ' (updated)'
WHERE  id = 1
RETURNING id, msg;

-- 用 DELETE ... RETURNING 查看删除了哪些数据
DELETE FROM logs_example
WHERE  id = 3
RETURNING *;

-- 串联操作，把从一张表中删除的行插入另一张表
DROP TABLE IF EXISTS log_archive;
CREATE TABLE log_archive (id bigint PRIMARY KEY, msg text, archived_at timestamptz DEFAULT current_timestamp);

WITH moved AS (
  DELETE FROM logs_example
  WHERE id <= 2
  RETURNING id, msg
)
INSERT INTO log_archive (id, msg)
SELECT id, msg FROM moved
RETURNING id;
```

`RETURNING` 可以接受 `SELECT` 列表中的各种写法，包括列引用、表达式、函数调用，甚至 `*`。`INSERT` 返回*插入后*的值，包括默认值和自动生成的标识列值。`UPDATE` 返回*更新后*的值。在本教程使用的 PostgreSQL 17 中，`OLD.col` 可用于触发器函数，不能直接写在 `RETURNING` 中。`DELETE` 返回删除前的行。

把操作串起来是 PostgreSQL 很实用的功能。例如，`WITH del AS (DELETE ... RETURNING) INSERT INTO archive SELECT * FROM del` 把删除和归档合并为一次原子操作。客户端只需与数据库往返一次，通常比在应用代码中分步处理更快也更简单。

运行示例：

```bash
$ psql -f source/returning.sql postgres
DROP TABLE
CREATE TABLE
 id |  msg  |              at
----+-------+-------------------------------
  1 | first | 2024-xx-xx xx:xx:xx.xxxxxx+00
(1 row)
 id
----
  2
  3
(2 rows)

 id |       msg
----+-----------------
  1 | first (updated)
(1 row)
 ...
```

**常见误区**
- `INSERT` 时忘记写 `RETURNING`，事后再用 `SELECT max(id) FROM t;` 查 ID。并发写入时，你可能拿到别人的 ID。请用 `RETURNING id` 获取刚插入的行的 ID。
- 多行 `INSERT ... RETURNING` 的结果看起来常与插入顺序一致，但这取决于执行器的处理方式，顺序没有保证。需要准确对应每一行时，请在 `VALUES` 和 `RETURNING` 中都包含同一个稳定的键。
- 在 `INSERT ... ON CONFLICT DO NOTHING` 中，`RETURNING` 不会返回因冲突而跳过的行。需要返回发生冲突的记录时，可以使用前面介绍过的 `DO UPDATE`。
- 有些驱动会把 `INSERT ... RETURNING` 当作有结果集的查询，而普通执行接口只返回行数。请查看所用语言的驱动 API。

**提示** 新建一行并获取 ID 的常用写法是 `INSERT INTO t (...) VALUES (...) RETURNING id`。无论 ID 来自 `bigint GENERATED AS IDENTITY`、`serial`、UUID 默认值，还是数据库提供的其他机制，都可以这样写。

**动手练习** 用一条语句插入三行，通过 `RETURNING id` 取回三个 ID。再运行 `UPDATE logs_example SET msg = msg WHERE id > 0 RETURNING id, msg;`，查看所有被更新的行（即使写回原值也算更新）。最后用 CTE 把操作串起来，把数据从 `logs_example` 移到 `log_archive`。

示例脚本 [returning.sql](../source/returning.sql)

下一章 [内连接与左连接](29-inner-and-left-join.md)

[返回目录](../README.md)
