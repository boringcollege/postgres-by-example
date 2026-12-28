# PostgreSQL 实例教程：函数与 PL/pgSQL

PostgreSQL 允许自定义函数。最简单的是 SQL 函数，函数体由一条或多条 SQL 语句组成，规划器常能将它内联到调用处。PL/pgSQL 函数则使用服务器内置的过程语言，支持变量、循环、条件分支和异常处理。编写触发器、复杂业务逻辑或一次性维护程序时都可以用它。还有 PL/Python、PL/Perl 等语言可选，建议先学默认安装的 PL/pgSQL。

**本章要点**
- 掌握 `CREATE FUNCTION` 的语法
- 区分 `LANGUAGE sql` 与 `LANGUAGE plpgsql`
- 了解函数的易变性分类，包括 `IMMUTABLE`、`STABLE` 和 `VOLATILE`
- 在 PL/pgSQL 中使用变量、`IF`、`LOOP` 和 `RAISE NOTICE`
- 了解 `SECURITY DEFINER` 及其对 `search_path` 的要求

```sql
-- 简单的 SQL 函数
CREATE OR REPLACE FUNCTION square(x integer)
RETURNS integer
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT x * x;
$$;

SELECT square(7) AS result;

-- 返回集合（多行）的 SQL 函数
CREATE OR REPLACE FUNCTION recent_orders(min_total numeric)
RETURNS TABLE (id integer, customer_id integer, total numeric)
LANGUAGE sql
STABLE
AS $$
  SELECT id, customer_id, total
  FROM orders_example
  WHERE total >= min_total
  ORDER BY id;
$$;

SELECT * FROM recent_orders(20);

-- 带控制流的 PL/pgSQL 函数
CREATE OR REPLACE FUNCTION classify_total(total numeric)
RETURNS text
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
  result text;
BEGIN
  IF total IS NULL THEN
    result := 'unknown';
  ELSIF total < 20 THEN
    result := 'small';
  ELSIF total < 100 THEN
    result := 'medium';
  ELSE
    result := 'large';
  END IF;
  RETURN result;
END;
$$;

SELECT id, total, classify_total(total) AS bucket
FROM orders_example
ORDER BY id;

-- 用循环和 RAISE NOTICE 输出消息
CREATE OR REPLACE FUNCTION ping(n integer)
RETURNS integer
LANGUAGE plpgsql
AS $$
DECLARE
  i integer;
BEGIN
  FOR i IN 1..n LOOP
    RAISE NOTICE 'ping %', i;
  END LOOP;
  RETURN n;
END;
$$;

SELECT ping(3);

-- 清理
DROP FUNCTION IF EXISTS square(integer);
DROP FUNCTION IF EXISTS recent_orders(numeric);
DROP FUNCTION IF EXISTS classify_total(numeric);
DROP FUNCTION IF EXISTS ping(integer);
```

声明函数时需要指定名称、参数列表、返回类型、语言和函数体，还可以指定易变性。使用美元符号引用（`$$ ... $$`）包住函数体，内部的单引号就不需要转义了。嵌套引用时可以使用不同的标签，例如 `$tag$ ... $tag$`。

函数的**易变性**会影响规划器能做哪些优化。
- `IMMUTABLE` 表示相同输入总会得到相同输出，不依赖数据库状态。规划器可以进行常量折叠，甚至在生成计划时提前算出结果。适合纯数学计算和确定性的字符串转换。
- `STABLE` 保证在同一条语句中，相同输入得到相同输出。不同语句的结果可以不同，例如读取表的函数。规划器有机会在语句内复用计算结果。`now()` 也属于这一类。
- 默认的 `VOLATILE` 表示即使在同一条语句中，结果也可能变化，例如 `random()`。修改数据的函数也必须使用这一类。每次需要函数值时都会重新求值。

分类不当会影响计划，甚至导致错误结果。全部使用默认的 `VOLATILE` 会错过优化机会。只有确实满足条件时才声明为 `IMMUTABLE` 或 `STABLE`。

准备好第 29 章的 `orders_example` 表后，运行以下命令。

```bash
$ psql -f source/functions-and-plpgsql.sql postgres
CREATE FUNCTION
 result
--------
     49
(1 row)
 ...
NOTICE:  ping 1
NOTICE:  ping 2
NOTICE:  ping 3
 ping
------
    3
(1 row)
```

**常见误区**
- `SECURITY DEFINER` 函数以所有者权限运行。若 `search_path` 包含不受信任用户可写的模式，函数可能访问错误的对象。应只列出可信模式，并把临时模式放在最后，例如 `SET search_path = pg_catalog, pg_temp`。详见[安全编写 SECURITY DEFINER 函数](https://www.postgresql.org/docs/17/sql-createfunction.html#SQL-CREATEFUNCTION-SECURITY)。
- 读取可变表数据的函数若标为 `IMMUTABLE`，规划器可能复用过时的值。只有结果完全取决于输入的函数才适合这个标记。
- 可以按参数类型重载函数，但容易引起歧义。`recent_orders(numeric)` 与 `recent_orders(integer)` 是两个不同的函数，传入整数字面量可能调用你没想到的版本。
- PL/pgSQL 语句用分号结束，关键字和未加双引号的标识符不区分大小写。给变量命名时注意避开保留字。

**提示** PostgreSQL 11 起支持存储过程（`CREATE PROCEDURE`）。在允许事务控制的调用环境中，过程体内可以执行 `COMMIT` 和 `ROLLBACK`。需要在表达式中返回值时用函数，需要控制事务的批处理可以用过程。

**动手练习** 写一个标为 `IMMUTABLE` 的 SQL 函数 `discount(price, pct)`，返回打折后的价格。在查询中试用它，执行 `SELECT id, total, discount(total, 10) FROM orders_example;`。再写一个 PL/pgSQL 函数求每位客户的最大订单金额。分别用循环和单条 SQL 实现，比较速度。

示例脚本 [functions-and-plpgsql.sql](../source/functions-and-plpgsql.sql)

下一章 [触发器](51-triggers.md)

[返回目录](../README.md)
