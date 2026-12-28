# PostgreSQL 实例教程：SELECT 基础

`SELECT` 是 SQL 的核心，用于读取数据。最简单的形式是省略 `FROM` 的 `SELECT expression`，它会计算表达式并返回一行。更常见的形式是 `SELECT columns FROM table`，表中每个符合条件的行都会对应一行结果。两种形式得到的都是一个**关系**，由行和列组成，可以用 `AS` 给列起别名。

**本章要点**
- 用 `SELECT` 查询字面量和表达式，无需查表
- 用 `AS` 为结果列命名
- 在一次查询中选择多列
- 从系统目录表中读取数据
- 区分列别名和表别名

```sql
-- 字面量和表达式无需 FROM
SELECT 1 AS one;
SELECT 2 + 3 AS sum, 10 / 4 AS quotient, 10 / 4.0 AS real_quotient;
SELECT 'hello' AS greeting, length('hello') AS chars;

-- 一行中返回多列
SELECT 1 AS a, 2 AS b, 'x' AS c;

-- 从表中读取数据（这里用的是系统目录）
SELECT relname, relkind
FROM pg_class
WHERE relname = 'pg_database'
LIMIT 1;
```

每条 `SELECT` 都会产生一个结果集。`AS column_name` 为输出列指定名称。省略它时，PostgreSQL 会为字面量生成 `?column?` 这样的名称，或沿用原来的列名。再看算术运算那一行。`10 / 4` 的两个操作数都是整数，所以结果是整数 `2`。`10 / 4.0` 有一个操作数属于 `numeric` 类型，不再做整数除法，结果为 `2.5`。计算平均值和比率时经常会碰到这个问题。

系统目录 `pg_class` 列出了各种**关系**，包括表、索引、视图、序列、物化视图等。可以通过 `relkind` 列区分它们（`r` 为普通表，`i` 为索引，`v` 为视图，`m` 为物化视图，`S` 为序列）。值得养成查看系统目录的习惯，数据库的结构信息都可以在这里找到。

运行示例：

```bash
$ psql -f source/select-basics.sql postgres
 one
-----
   1
(1 row)

 sum | quotient | real_quotient
-----+----------+---------------
   5 |        2 |            2.5
(1 row)

 greeting | chars
----------+-------
 hello    |     5
(1 row)

 a | b | c
---+---+---
 1 | 2 | x
(1 row)

   relname   | relkind
-------------+---------
 pg_database | r
(1 row)
```

**常见误区**
- 忘记给表达式加 `AS`。单独写 `SELECT count(*)` 没问题，但像 `SELECT count(*) FROM ... WHERE total > 0 GROUP BY id` 这样的查询，缺少 `AS order_count` 就不容易看出统计的是什么。建议给派生列都起个别名。
- 整数除法 `1 / 2` 返回 `0`。可以显式转换一侧的类型，如 `1::numeric / 2`，也可以写成 `1.0 / 2`。
- 初学 SQL 很容易混淆单双引号。`'hello'` 是字符串字面量，`"hello"` 是标识符（例如列名或表名）。

**提示** 同一条查询里可以自由搭配不同种类的列，例如 `SELECT id, name, id * 2 AS doubled, current_timestamp AS fetched_at FROM fruits;`。结果列按书写顺序排列，并采用指定的别名。

**动手练习** 运行 `SELECT 10 * 2 AS twenty;`。然后试试 `SELECT relname FROM pg_class WHERE relkind = 'r' LIMIT 5;`，查看数据库中五张表的名称。在 `relname` 后加上 `, relkind`，观察结果的变化。

示例脚本 [select-basics.sql](../source/select-basics.sql)

下一章 [用 WHERE 筛选行](04-where.md)

[返回目录](../README.md)
