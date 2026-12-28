# PostgreSQL 实例教程：用 DISTINCT 去重

`DISTINCT` 从结果集中删除重复行。去重时会考虑查询选出的整行，因此 `DISTINCT a, b` 保留的是 `(a, b)` 的不同组合，并不会按 `a` 去重再随便选一个 `b`。PostgreSQL 还提供了更灵活的 `DISTINCT ON (expr)`，为 `expr` 的每个不同取值保留一行，尤其适合查询每组中最新的一条记录。

**本章要点**
- 用 `DISTINCT` 去重
- 理解 `DISTINCT` 如何作用于查询选出的所有列
- 使用 PostgreSQL 特有的 `DISTINCT ON (expr)`
- 了解 `DISTINCT` 如何处理 `NULL`
- 判断何时该用 `GROUP BY`

```sql
-- 取一列中不重复的值
SELECT DISTINCT name FROM fruits ORDER BY name LIMIT 5;

-- 取多列中不重复的值组合
SELECT DISTINCT id, name FROM fruits ORDER BY id LIMIT 3;

-- DISTINCT ON 为表达式的每个不同取值保留一行
-- 这里按名称首字母分组，每组保留 id 最小的一行
SELECT DISTINCT ON (substring(name, 1, 1)) substring(name, 1, 1) AS letter, id, name
FROM fruits
ORDER BY substring(name, 1, 1), id;

-- DISTINCT 将多个 NULL 视为同一个值
SELECT DISTINCT n FROM (VALUES (1), (NULL), (NULL), (2)) AS t(n) ORDER BY n;
```

示例表 `fruits` 中所有名称都不同，所以 `DISTINCT name` 返回的行与 `SELECT name` 相同。选出多列时，只有列出的**所有**值都相同，`DISTINCT` 才会把两行视为重复行。

要取每组的第一行，PostgreSQL 的 `DISTINCT ON (substring(name, 1, 1))` 非常方便。`ON (...)` 中的表达式决定如何分组，`ORDER BY` 决定每组保留哪一行，即排序后的第一行。要注意，`ORDER BY` 必须以 `ON` 中的表达式开头，再补上决定组内顺序的排序键，这样才能确定哪一行排在最前。

去重时，`DISTINCT` 将两个 `NULL` 视为相同。考虑到 `NULL = NULL` 的结果是未知，这似乎不太直观，但 SQL 标准就是这样规定的。

运行示例：

```bash
$ psql -f source/distinct.sql postgres
    name
------------
 apple
 banana
 cherry
 date
 elderberry
(5 rows)
 ...
```

**常见误区**
- `SELECT DISTINCT a, b FROM t` 按 `(a, b)` 组合去重。即使把它写成 `SELECT DISTINCT a, (b) FROM t`，也不会变成按 `a` 去重、任取一个 `b`。
- `DISTINCT` 会限制 `ORDER BY` 的写法。按没有出现在 `SELECT DISTINCT` 输出列表中的列排序会报错，因为去重后的一行可能对应这一列的多个值。
- `DISTINCT ON` 不属于标准 SQL。需要兼容其他数据库时，可改用后面会讲到的窗口函数（`ROW_NUMBER() OVER (PARTITION BY ...)`）。
- 在大表上执行 `SELECT DISTINCT` 通常需要排序或哈希运算。如果只关心有没有重复项，可以用 `GROUP BY ... HAVING COUNT(*) > 1` 或聚合函数。

**提示** `count(DISTINCT col)` 统计 `col` 中不同的非空值有多少个。它需要去重，所以一般比 `count(*)` 慢，但无需子查询就能回答“有多少种不同的值”。

**动手练习** 插入一行已有的名称，例如 `INSERT INTO fruits (id, name) VALUES (10, 'apple');`，再运行 `SELECT DISTINCT name FROM fruits ORDER BY name;`。结果行数应该不变。接着用 `DISTINCT ON (name)` 为每个名称保留编号**最大**的一行。提示：试试 `ORDER BY name, id DESC`。

示例脚本 [distinct.sql](../source/distinct.sql)

下一章 [理解 NULL](09-nulls.md)

[返回目录](../README.md)
