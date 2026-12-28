# PostgreSQL 实例教程：表达式

凡是 PostgreSQL 能计算出单个值的内容，都可以称为**表达式**，例如字面量、列引用、算术运算、函数调用、`CASE`，甚至是另一条返回单个值的 `SELECT` 查询。表达式几乎处处可见，包括输出列列表、`WHERE`、`ORDER BY`、`GROUP BY` 和索引定义。熟练使用表达式是掌握 SQL 的关键。

**本章要点**
- 编写算术、字符串和布尔表达式
- 在表达式中调用内置函数
- 在 `SELECT`、`WHERE` 和 `ORDER BY` 中使用表达式
- 用 `::` 和 `CAST(... AS ...)` 转换类型
- 用 `AS` 给表达式结果命名

```sql
-- 算术运算与字符串拼接
SELECT 10 + 2 AS sum, 10 * 2 AS product, 10 / 4 AS int_div, 10 / 4.0 AS real_div;
SELECT 'Hello ' || 'world' AS greeting;
SELECT 'fruit_' || 1 AS labeled;  -- 使用 || 拼接时，数字会转换为文本

-- 在表达式中调用函数
SELECT upper(name), length(name), name || ' (#' || id || ')' AS label
FROM fruits ORDER BY id LIMIT 3;

-- 在 WHERE 中使用表达式
SELECT * FROM fruits WHERE id * 2 > 4 ORDER BY id LIMIT 3;

-- 在 ORDER BY 中使用表达式
SELECT id, name FROM fruits ORDER BY length(name) DESC LIMIT 3;

-- 类型转换
SELECT '42'::integer AS to_int, 42::text AS to_text, '2024-01-15'::date AS to_date;
SELECT CAST(3.7 AS integer) AS rounded_down;  -- SQL 标准的类型转换语法
```

`||` 运算符可以拼接字符串。在 PostgreSQL 中，如果一侧是文本，而另一侧是数字等非文本值，后者会转换为文本，因此 `'id_' || 5` 可以正常运行。`+`、`-`、`*`、`/`、`%` 是常用的算术运算符。记住，整数除法会向零截断。

PostgreSQL 有两种类型转换写法。`value::type` 是 PostgreSQL 特有的简写，也是常用的写法。`CAST(value AS type)` 符合 SQL 标准，表达式复杂时读起来更清楚。两者的执行效果相同。

`WHERE` 和 `ORDER BY` 中的表达式可能需要对每个候选行求值，因此在这些位置调用函数可能导致无法利用索引。`WHERE lower(email) = 'a@b.com'` 无法直接利用 `email` 上的普通索引，但可以利用 `CREATE INDEX ON users (lower(email))` 创建的**表达式索引**。

运行示例：

```bash
$ psql -f source/expressions.sql postgres
 sum | product | int_div | real_div
-----+---------+---------+----------
  12 |      20 |       2 |      2.5
(1 row)

   greeting
-------------
 Hello world
(1 row)
 ...
```

**常见误区**
- 整数除法可能返回 `0`，例如 `1 / 2` 的结果就是 `0`。可以写成 `1.0 / 2` 或 `1::numeric / 2`，也可以使用 `numeric` 类型的列。
- 转换无法解析的字符串会报错，例如 `'abc'::integer`。与 MySQL 相比，PostgreSQL 对这类类型转换的要求更严格。
- 如果 `CASE` 各分支返回的类型不兼容，就会出现类型不匹配错误。请将它们转换成共同的类型。
- 运算符有优先级，例如 `1 + 2 * 3` 的结果是 `7`。不确定时就加括号。

**提示** 同一条查询中多次用到同一个表达式时，可以把它写在公用表表达式（CTE）或派生表里，只写一次。虽然 PostgreSQL 能优化不少重复计算，集中书写仍有助于保持代码简洁。

**动手练习** 运行 `SELECT id, name, id || ': ' || name AS label FROM fruits ORDER BY id LIMIT 3;`。然后试试 `SELECT name FROM fruits WHERE length(name) > 5;`。最后练习类型转换，运行 `SELECT '3.14'::numeric * 2 AS doubled;`。

示例脚本 [expressions.sql](../source/expressions.sql)

下一章 [数值类型](11-numeric-types.md)

[返回目录](../README.md)
