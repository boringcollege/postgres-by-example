# PostgreSQL 实例教程：数值类型

PostgreSQL 的数值类型分为三类，分别是整数、精确十进制数和浮点数。整数运算快，占用空间小，适合存储计数和编号。`numeric`（也叫 `decimal`）支持精确运算，这对处理金额至关重要。浮点数（`real`、`double precision`）运算快、占用空间小，但可能产生细微的舍入误差，不适合存储金额。

**本章要点**
- 认识整数类型 `smallint`、`integer` 和 `bigint`
- 使用精确十进制类型 `numeric(p, s)` 和不限定精度的 `numeric`
- 认识浮点类型 `real` 和 `double precision`
- 理解精度与小数位数的关系
- 根据实际用途选择合适的数值类型

```sql
-- 整数类型
SELECT 1::smallint AS s, 1::integer AS i, 1000000::bigint AS b;

-- 取值范围：smallint 为 -32768 至 32767，integer 约为正负 21 亿，bigint 范围更大
SELECT pg_typeof(1) AS literal_int_type;  -- 默认为 'integer'

-- 精确十进制数，写作 numeric(精度, 小数位数)
-- 精度指总位数，小数位数指小数点后的位数
SELECT 3.14::numeric(4, 2) AS pi, 12345.67::numeric(7, 2) AS money;

-- 不指定精度和小数位数的 numeric 能在类型允许的范围内保留完整精度
SELECT '0.1'::numeric + '0.2'::numeric AS exact;  -- 结果正好是 0.3

-- 浮点数表示近似值，但运算很快
SELECT 0.1::double precision + 0.2::double precision AS approximate;  -- 0.30000000000000004

-- 实用的序列生成函数
SELECT generate_series(1, 5) AS n;
```

`integer` 是默认的整数类型，字面量 `1` 就会解析成这种类型。如果数值可能超过 20 亿（如大表中的行号、从纪元起算的毫秒数等），可以改用 `bigint`。`smallint` 节省的存储空间通常不多，还更容易超出取值范围，选用前应权衡利弊。

在常见的 `numeric(p, s)` 声明中，总位数最多为 `p` 位，其中小数点后占 `s` 位。`numeric(10, 2)` 可存储从 `-99,999,999.99` 到 `99,999,999.99` 的数。省略 `p` 和 `s` 后，`numeric` 能在类型允许的范围内保留完整精度。它的运算比定长整数慢，但能精确表示十进制数，适合存储金额、实验室测量值以及其他不能接受舍入误差的数据。

`real`（4 字节，约 6 位有效数字）和 `double precision`（8 字节，约 15 位有效数字）都是 IEEE 754 浮点类型。它们速度快、占用空间小，但在双精度浮点运算中，`0.1 + 0.2` 的结果并不精确等于 `0.3`。允许少量误差的物理测量、机器学习特征和统计汇总等场景适合使用浮点数。

运行示例：

```bash
$ psql -f source/numeric-types.sql postgres
 s | i |    b
---+---+---------
 1 | 1 | 1000000
(1 row)
 ...
 exact
-------
 0.3
(1 row)

   approximate
------------------
 0.30000000000000004
(1 row)
```

**常见误区**
- 用 `double precision` 存储金额，迟早会碰到精确到分时的舍入问题。可用 `numeric(p, 2)` 或不限定精度的 `numeric`，让数据库做精确运算。
- 给大表的编号列选用 `integer`，可能会触及约 21 亿的上限。预计会持续增长的主键，建议默认用 `bigint`。
- 转换含有非数字字符的字符串时要小心。例如 `'$5'::numeric` 会报错，应先去掉货币符号再转换。
- 整数相除时，`7 / 2` 得到 `3`，要得到 `3.5` 可以写成 `7::numeric / 2`。

**提示** 不确定表达式的类型时，`pg_typeof(expression)` 可以返回推断出的类型。例如，`SELECT pg_typeof(1 / 2);` 返回 `integer`，而 `SELECT pg_typeof(1.0 / 2);` 返回 `numeric`。

**动手练习** 建一张小表，编号列用 `integer`，价格列用 `numeric(10, 2)`，再插入数据并查看结果。依次运行 `CREATE TEMP TABLE p(id integer, price numeric(10,2)); INSERT INTO p VALUES (1, 9.99), (2, 1234.5); SELECT * FROM p;`。最后运行 `SELECT 0.1::real + 0.2::real;`，观察结果。

示例脚本 [numeric-types.sql](../source/numeric-types.sql)

下一章 [文本类型](12-text-types.md)

[返回目录](../README.md)
