# PostgreSQL 实例教程：理解 NULL

SQL 用 `NULL` 表示**未知**或**缺失**。它既不是零，也不是空字符串。用等号将它与任何值比较，哪怕是另一个 `NULL`，也得不到真。这种三值逻辑（真、假、未知）很容易让人写错 SQL，不过弄懂规则后就不难掌握。

**本章要点**
- 理解 `NULL` 的含义
- 用 `IS NULL` 和 `IS NOT NULL` 判断空值
- 了解 `NULL` 如何在表达式和比较运算中传递
- 理解 `AND` 和 `OR` 遇到 `NULL` 时的三值逻辑
- 用 `COALESCE` 和 `NULLIF` 在空值与其他值之间转换

```sql
-- NULL 表示缺失或未知
SELECT 1 AS a, NULL AS b;

-- = NULL 的结果为 NULL，条件不成立，因此返回 0 行
SELECT * FROM (VALUES (1, NULL)) AS t(id, name) WHERE name = NULL;

-- 用 IS NULL 或 IS NOT NULL 正确判断空值
SELECT * FROM (VALUES (1, NULL)) AS t(id, name) WHERE name IS NULL;
SELECT * FROM (VALUES (1, 'x')) AS t(id, name) WHERE name IS NOT NULL;

-- 涉及 NULL 的算术运算结果为 NULL
SELECT 1 + NULL AS one_plus_null, 'a' || NULL AS concat_null;

-- COALESCE 返回第一个非空参数
SELECT COALESCE(NULL, NULL, 'default') AS coalesced;

-- NULLIF 在两个参数相等时返回 NULL，否则返回第一个参数
SELECT NULLIF(0, 0) AS hides_zero, NULLIF(5, 0) AS keeps_five;

-- 三值逻辑
SELECT (TRUE AND NULL) AS t_and_n, (TRUE OR NULL) AS t_or_n, (FALSE AND NULL) AS f_and_n;
```

`= NULL` 无法判断空值，因为比较结果是 `NULL`，`WHERE` 只保留条件为 `TRUE` 的行，所以会过滤掉这一行。`<>`、`<`、`>` 等普通比较只要一侧为 `NULL`，结果通常也是 `NULL`。使用 `IN`、`BETWEEN` 时也要留意这种影响。例外包括 `IS NULL`、`IS NOT NULL`、`IS DISTINCT FROM` 和 `IS NOT DISTINCT FROM`，后两者分别相当于能处理空值的 `<>` 和 `=`。

`COALESCE(a, b, c)` 返回第一个非空参数，是提供默认值的标准写法，如 `COALESCE(nickname, first_name, 'Anonymous')`。当 `a = b` 成立时，`NULLIF(a, b)` 返回 `NULL`，适合把用来标记数据缺失的特殊值还原为空值，例如 `NULLIF(comment, '')`。

三值逻辑的这几条规则很值得记住。`TRUE OR NULL` 是 `TRUE`，因为至少有一侧为真。`TRUE AND NULL` 是 `NULL`，因为另一侧未知。`FALSE AND NULL` 是 `FALSE`，只要有一侧为假就够了。`FALSE OR NULL` 则是 `NULL`。

运行示例：

```bash
$ psql -f source/nulls.sql postgres
 a | b
---+---
 1 |
(1 row)
 ...
```

**常见误区**
- 容易忘记许多聚合函数会**跳过**空值。`SUM`、`AVG`、`MIN`、`MAX` 和 `COUNT(col)` 都会忽略空值输入，`COUNT(*)` 则统计所有行，包括含有空值的行。
- 如果子查询中哪怕只有一个 `NULL`，用 `NOT IN (subquery)` 筛选也会得到空结果，因为 `x <> NULL` 的结果是 `NULL`。优先考虑 `NOT EXISTS`。
- 用 `<>` 比较两个 `NULL` 得到未知，但用 `DISTINCT` 去重时两个空值会合并。SQL 标准在这两处采用了不同的规则，确实容易让人混淆。
- 默认情况下，`ORDER BY col ASC` 将空值放在最后，`DESC` 将空值放在最前。可以写明 `NULLS FIRST` 或 `NULLS LAST`，确保位置符合预期。

**提示** 如果希望把两个空值也判为相等，可以使用 `IS NOT DISTINCT FROM`。例如，当 `a` 和 `b` 相等或两者都为 `NULL` 时，`WHERE a IS NOT DISTINCT FROM b` 的条件为真。

**动手练习** 依次运行 `SELECT 1 = NULL;`、`SELECT 1 IS NOT NULL;` 和 `SELECT NULL IS NOT DISTINCT FROM NULL;`，比较结果。然后试试 `SELECT count(*) AS rows, count(b) AS non_null_b FROM (VALUES (1, NULL), (2, 'x')) AS t(a, b);`。

示例脚本 [nulls.sql](../source/nulls.sql)

下一章 [表达式](10-expressions.md)

[返回目录](../README.md)
