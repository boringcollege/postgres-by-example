# PostgreSQL 实例教程：字符串函数与数值函数

PostgreSQL 内置了数百个函数。字符串和数学函数就能应付大多数日常需求，包括转换大小写、填充、去掉首尾字符、拆分、替换、计算哈希，以及取整、求绝对值、取模、乘方和生成随机数。熟悉常用函数后，你会发现它们经常派得上用场。

**本章要点**
- 常用字符串函数 `upper`、`lower`、`length`、`substring`、`position`、`trim`、`replace` 和 `split_part`
- 用 `||` 和 `concat` 拼接字符串
- 用 `~`、`~*`、`regexp_replace` 和 `regexp_match` 处理正则表达式
- 常用数值函数 `abs`、`round`、`ceil`、`floor`、`mod`、`power` 和 `random`
- 用 `\df` 元命令查找更多函数

```sql
-- 转换大小写和计算长度
SELECT upper('hello') AS u, lower('HELLO') AS l, length('hello') AS len;

-- 截取子串的 SQL 标准写法和函数调用写法
SELECT substring('postgresql' FROM 1 FOR 8) AS sql_form,
       substring('postgresql', 1, 8)        AS fn_form;

-- 查找位置，序号从 1 开始，找不到时返回 0
SELECT position('gre' IN 'postgresql') AS pos;

-- 去掉首尾字符和替换字符串
SELECT trim('  hi  ')                         AS trimmed,
       trim(both '/' FROM '/path/to/file/')   AS path_trim,
       replace('a-b-c', '-', '.')             AS replaced;

-- 拆分字符串
SELECT split_part('a.b.c.d', '.', 2)                  AS second_part,
       string_to_array('a,b,c', ',')                  AS as_array;

-- 拼接字符串时，concat 跳过 NULL，|| 遇到 NULL 则返回 NULL
SELECT 'a' || NULL AS pipe_null,
       concat('a', NULL, 'b') AS concat_null;

-- 正则匹配，~ 区分大小写，~* 忽略大小写
SELECT 'PostgreSQL' ~ 'gres' AS match,
       'PostgreSQL' ~* 'POSTGRE' AS imatch,
       regexp_replace('a1b2c3', '[0-9]', '#', 'g') AS no_digits;

-- 数值函数，包括 abs、round、ceil、floor、mod、power 和 random
SELECT abs(-5)                AS a,
       round(3.14159, 2)      AS r,
       ceil(2.1)              AS c,
       floor(2.9)             AS f,
       mod(10, 3)             AS m,
       power(2, 10)           AS p,
       round((random() * 100)::numeric, 2) AS rand;
```

`substring` 有两种写法，分别是 SQL 标准形式 `substring(str FROM start FOR n)` 和函数调用形式 `substring(str, start, n)`。两者都从 1 开始计数。

`concat` 和 `||` 对 NULL 的处理不同。`'a' || NULL` 的结果是 NULL，因为只要有一个操作数为 NULL，整个拼接表达式就返回 NULL。而 `concat('a', NULL, 'b')` 返回 `'ab'`，因为 `concat` 会跳过 NULL，效果相当于把它当成空字符串。请根据需要选择。

用 `~` 和 `~*` 可以快速判断字符串是否匹配正则表达式。要做替换，常用 `regexp_replace(text, pattern, replacement [, flags])`。默认只替换第一处匹配，加上 `'g'` 标志可替换所有匹配。`regexp_match` 能返回捕获组的内容。

多数数值函数从名称就能看出用途。`random()` 返回 `[0, 1)` 范围内的 `double precision` 值，乘以适当的倍数再转换类型，就可以得到所需范围的随机数。需要密码学安全的随机字节时，请用 `pgcrypto` 扩展的 `gen_random_bytes`。

运行示例：

```bash
$ psql -f source/string-and-numeric-functions.sql postgres
   u   |   l   | len
-------+-------+-----
 HELLO | hello |   5
(1 row)
 ...
```

**常见误区**
- 有些编程语言的下标从 0 开始，PostgreSQL 的 `substring` 则从 1 开始计数。
- `replace` 按字面值替换字符串。要按正则表达式替换，请用 `regexp_replace`。
- `random()` **不具备密码学安全性**。涉及安全的场景请使用 `pgcrypto` 的 `gen_random_bytes`。
- `length` 统计字符数，`octet_length` 统计字节数。文本含有 UTF-8 多字节字符时，两者的结果会不同。
- 注意 `round` 的参数类型。对 `numeric`，恰好居中的值会向远离零的方向舍入，所以 `round(0.5)` 得 1，`round(1.5)` 得 2。对 `double precision`，多数平台会舍入到最近的偶数，对应结果为 0 和 2。需要确定的舍入规则时，先转换成 `numeric`。

**提示** 在交互式 psql 中，`\df *upper*` 会列出名称含有“upper”的所有函数。用 `\df+ upper` 可以查看更多信息，包括源码和所有者。用这两个命令就能方便地探索现有函数。

**动手练习** 用 `SELECT upper(name) || ' [' || length(name) || ']' FROM fruits;` 拼出标签。执行 `SELECT customer_id, round(avg(total), 2) FROM orders_example GROUP BY customer_id;`，把各客户的平均金额四舍五入到两位小数。再用正则表达式找出以元音字母开头的名称，执行 `SELECT name FROM fruits WHERE name ~* '^[aeiou]';`。

示例脚本 [string-and-numeric-functions.sql](../source/string-and-numeric-functions.sql)

下一章 [日期函数与 COALESCE](41-date-functions-and-coalesce.md)

[返回目录](../README.md)
