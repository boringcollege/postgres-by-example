# PostgreSQL 实例教程：触发器

表上发生指定事件时，PostgreSQL 会通过触发器自动调用函数。事件包括 `INSERT`、`UPDATE`、`DELETE` 和 `TRUNCATE`。触发时机可选操作前（`BEFORE`）或操作后（`AFTER`），触发频率可按行或按语句设置。触发器常用来保证类型系统无法表达的约束、审计数据变更、维护为提高性能而冗余存储的数据，以及自动更新 `updated_at` 时间戳。

**本章要点**
- 区分 `BEFORE` 与 `AFTER`
- 区分行级（`FOR EACH ROW`）和语句级（`FOR EACH STATEMENT`）触发器
- 使用行变量 `NEW` 和 `OLD`
- 自动更新 `updated_at`
- 用审计触发器把变更写入另一张表

```sql
-- 准备示例数据
DROP TABLE IF EXISTS articles_example;
DROP TABLE IF EXISTS articles_audit;
CREATE TABLE articles_example (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  title       text NOT NULL,
  body        text NOT NULL,
  created_at  timestamptz NOT NULL DEFAULT current_timestamp,
  updated_at  timestamptz NOT NULL DEFAULT current_timestamp
);

CREATE TABLE articles_audit (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  article_id  bigint NOT NULL,
  action      text   NOT NULL,
  by_user     text   NOT NULL DEFAULT current_user,
  at          timestamptz NOT NULL DEFAULT current_timestamp,
  old_row     jsonb,
  new_row     jsonb
);

-- 触发器函数，在每次 UPDATE 前更新 updated_at
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at := current_timestamp;
  RETURN NEW;
END;
$$;

CREATE TRIGGER articles_updated_at
BEFORE UPDATE ON articles_example
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- 触发器函数，在每次变更后写入审计日志
CREATE OR REPLACE FUNCTION audit_article_change()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO articles_audit (article_id, action, old_row, new_row)
  VALUES (
    COALESCE(NEW.id, OLD.id),
    TG_OP,
    CASE WHEN TG_OP IN ('UPDATE', 'DELETE') THEN to_jsonb(OLD) END,
    CASE WHEN TG_OP IN ('INSERT', 'UPDATE') THEN to_jsonb(NEW) END
  );
  RETURN NULL;  -- AFTER 触发器的返回值会被忽略
END;
$$;

CREATE TRIGGER articles_audit
AFTER INSERT OR UPDATE OR DELETE ON articles_example
FOR EACH ROW
EXECUTE FUNCTION audit_article_change();

-- 测试触发器
INSERT INTO articles_example (title, body) VALUES ('Hello', 'world');
UPDATE articles_example SET body = 'edited world' WHERE title = 'Hello';
DELETE FROM articles_example;

SELECT * FROM articles_audit ORDER BY id;

-- 清理
DROP TRIGGER IF EXISTS articles_updated_at ON articles_example;
DROP TRIGGER IF EXISTS articles_audit ON articles_example;
DROP FUNCTION IF EXISTS set_updated_at();
DROP FUNCTION IF EXISTS audit_article_change();
DROP TABLE IF EXISTS articles_example;
DROP TABLE IF EXISTS articles_audit;
```

创建触发器需要两部分。先定义返回类型为 `trigger` 的触发器函数，再用触发器把函数绑定到表和事件上。函数中可以使用以下变量。

- `NEW` 是插入或更新后的新行，适用于 `INSERT` 和 `UPDATE`。
- `OLD` 是更新或删除前的旧行，适用于 `UPDATE` 和 `DELETE`。
- `TG_OP` 表示操作类型，取值为 `'INSERT'`、`'UPDATE'`、`'DELETE'` 或 `'TRUNCATE'`。
- `TG_TABLE_NAME` 等变量提供表名等信息，便于在不同表上复用函数。

在插入或更新的 `BEFORE ROW` 触发器中，返回 `NEW` 会继续处理这一行，你也可以先修改它。返回 `NULL` 会跳过这一行。`AFTER ROW` 触发器运行时操作已经发生，返回值会被忽略。语句级触发器（`FOR EACH STATEMENT`）无论影响多少行都只执行一次，没有可用的 `NEW` 或 `OLD` 行。

自动维护 `updated_at` 是很常见的用法。只需定义一个触发器函数，就可以把它绑定到每张带有 `updated_at` 列的表上。

运行以下命令。

```bash
$ psql -f source/triggers.sql postgres
DROP TABLE
DROP TABLE
CREATE TABLE
CREATE TABLE
CREATE FUNCTION
CREATE TRIGGER
CREATE FUNCTION
CREATE TRIGGER
INSERT 0 1
UPDATE 1
DELETE 1
 id | article_id | action  | by_user  |              at               | old_row | new_row
----+------------+---------+----------+-------------------------------+---------+---------
  1 |          1 | INSERT  | your_user | 2026-xx-xx ...                |         | {"id":1,...}
  2 |          1 | UPDATE  | your_user | 2026-xx-xx ...                | {...}   | {...}
  3 |          1 | DELETE  | your_user | 2026-xx-xx ...                | {...}   |
(3 rows)
 ...
```

**常见误区**
- 行级 `BEFORE` 触发器返回 `NULL` 时会跳过这一行的插入或更新，且不会报错。除非有意跳过，否则记得返回 `NEW`。
- 触发器与触发它的语句在同一个事务内执行。把耗时的逻辑放进触发器会拖慢每次修改。
- `COPY ... FROM` 会触发插入触发器。`TRUNCATE` 只触发语句级触发器，不会逐行触发。
- 把业务逻辑放进触发器，读应用代码时很难发现这些逻辑。许多团队只用触发器处理时间戳、审计等通用工作，把业务逻辑留在应用中。

**提示** 触发器再次更新同一张表时可能递归调用自身。可用 `pg_trigger_depth()` 检查嵌套深度。例如在更新触发器中加入 `IF pg_trigger_depth() > 1 THEN RETURN NEW; END IF;`。注意这也会跳过由其他触发器间接引发的嵌套调用。

**动手练习** 给 `fruits` 增加 `updated_at` 列，并绑定上面的触发器函数。请在清理函数前操作，或重新创建函数。更新一行，确认时间戳发生变化。再添加一个 `BEFORE INSERT` 触发器，自动把 `name` 转成大写，插入一行看看效果。

示例脚本 [triggers.sql](../source/triggers.sql)

下一章 [全文检索](52-full-text-search.md)

[返回目录](../README.md)
