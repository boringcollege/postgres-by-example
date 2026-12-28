# PostgreSQL 实例教程：文本类型

PostgreSQL 提供三种常用字符类型。`text` 无需指定长度上限，`varchar(n)` 长度可变，最多容纳 `n` 个字符，`char(n)` 固定为 `n` 个字符，不足时用空格补齐。几乎所有场合都可以优先选 `text`。如果你习惯了 MySQL，请留意 PostgreSQL 的 `text` 和 `varchar` 在性能上基本相同，除非要让数据库强制限制长度，否则设置上限并没有额外好处。

**本章要点**
- 了解三种文本类型各自适合的场景
- 理解为什么在 PostgreSQL 中通常首选 `text`
- 用 `length`、`char_length`、`octet_length` 计算长度
- 了解排序规则如何影响文本排序和比较
- 理解 PostgreSQL 如何按数据库编码（通常是 UTF-8）存储文本

```sql
-- text 无需指定长度上限，建议优先使用
SELECT 'hello'::text AS t, length('hello'::text) AS chars;

-- varchar(n) 类似于 text，但会限制最大长度
SELECT 'hi'::varchar(10) AS v, length('hi'::varchar(10)) AS chars;

-- char(n) 长度固定，不足时用空格补齐
SELECT 'ab'::char(5) AS c, length('ab'::char(5)) AS chars, '|' || 'ab'::char(5) || '|' AS padded;

-- 比较 char_length 和 octet_length 处理多字节文本时的结果
SELECT char_length('café') AS chars, octet_length('café') AS bytes;

-- 初识排序规则，观察按字节排序时大小写的先后顺序
SELECT * FROM (VALUES ('apple'), ('Banana'), ('cherry')) AS t(name)
ORDER BY name COLLATE "C";
```

`text` 是最常用的文本类型。它无需预先指定字符串长度，适用于大多数应用的文本列。PostgreSQL 内部以同样的方式存储 `text` 和 `varchar`。对于很大的值，会采用 TOAST（超大属性存储技术）来保持主表紧凑。

可以把 `varchar(n)` 理解为带长度检查的 `text`。只有确实需要限制长度时才值得使用，例如对接的系统有此要求。不指定长度的 `varchar` 用起来与 `text` 相同。

`char(n)` 是历史悠久的定长类型。存储时它会用空格把值补齐到 `n` 个字符，某些操作又会去掉这些空格，结果往往出人意料。除非有明确的需求，例如对接要求定长编码的系统，否则建议避免使用 `char(n)`。

运行示例：

```bash
$ psql -f source/text-types.sql postgres
   t   | chars
-------+-------
 hello |     5
(1 row)

 v  | chars
----+-------
 hi |     2
(1 row)

   c   | chars | padded
-------+-------+--------
 ab    |     2 | |ab|
(1 row)
 ...
```

**常见误区**
- 习惯性地选择 `varchar(255)` 在 PostgreSQL 中没有性能收益。建议使用 `text`。如果业务要求限制长度，可以在应用中检查，也可以添加 `CHECK` 约束。
- `char(n)` 会自动补空格，`'foo'::char(10)` 实际存储为 `'foo       '`。
- 遇到多字节字符时，要先想清楚要计算哪种长度。`length('café')` 返回 4 个字符，而 `octet_length` 在 UTF-8 编码下返回 5 个字节。
- 文本排序和比较受数据库排序规则（如 `LC_COLLATE`）影响。要按字节顺序排序，可以用 `COLLATE "C"`，通常速度更快，结果也更容易预测。

**提示** 如果文本列需要忽略大小写，可以考虑安装 `citext` 扩展（`CREATE EXTENSION citext`）。对这种类型的列使用 `=` 和 `LIKE` 时会忽略大小写，查询里就不必到处调用 `LOWER()` 了。

**动手练习** 运行 `SELECT length('x'::text), length('x'::char(3));` 比较长度。两者都返回 1，因为 `length` 会忽略 `char(3)` 末尾的填充空格。用 `octet_length('x'::char(3))` 则能看到它占用 3 个字节。再试试 `SELECT 'foo   '::char(6) = 'foo'::char(3);`，结果是 `true`，因为 `char` 之间的比较也会忽略末尾空格。

示例脚本 [text-types.sql](../source/text-types.sql)

下一章 [布尔值与日期时间](13-boolean-and-dates.md)

[返回目录](../README.md)
