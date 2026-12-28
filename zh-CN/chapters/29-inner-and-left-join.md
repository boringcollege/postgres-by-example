# PostgreSQL 实例教程：内连接与左连接

连接根据匹配条件，把两张或多张表中的行组合起来。用它就能把分散在各张表中的数据组织成应用需要的样子。`INNER JOIN` 只保留两侧满足匹配条件的行。`LEFT JOIN`（也叫 `LEFT OUTER JOIN`）保留左表的所有行，右表没有匹配行时，相应的列用 NULL 填充。掌握连接是学好 SQL 的关键。

**本章要点**
- 用 `INNER JOIN` 和 `ON` 只保留匹配的行
- 用 `LEFT JOIN` 保留左表所有行，右表无匹配时用 NULL 填充
- 用表别名（`c`、`o`）提高可读性
- 区分在连接条件中筛选和在 `WHERE` 子句中筛选
- 用 `USING (col)` 简写 `ON a.col = b.col`

```sql
-- 准备两张演示连接的小表
DROP TABLE IF EXISTS orders_example;
DROP TABLE IF EXISTS customers_example;

CREATE TABLE customers_example (
  id   integer PRIMARY KEY,
  name text NOT NULL
);

CREATE TABLE orders_example (
  id          integer PRIMARY KEY,
  customer_id integer,                      -- 为了演示无法匹配的行，这里特意不加外键约束
  total       numeric(10, 2) NOT NULL
);

INSERT INTO customers_example VALUES (1, 'Alice'), (2, 'Bob'), (3, 'Carol');
INSERT INTO orders_example   VALUES (1, 1, 50), (2, 1, 30), (3, 99, 10);  -- 订单 3 指向一个不存在的客户

-- 内连接（INNER JOIN）只保留两侧能匹配的行
SELECT c.name, o.id AS order_id, o.total
FROM customers_example c
INNER JOIN orders_example o ON o.customer_id = c.id
ORDER BY o.id;

-- 左连接（LEFT JOIN）保留所有客户，包括没有订单的客户
SELECT c.name, o.id AS order_id, o.total
FROM customers_example c
LEFT JOIN orders_example o ON o.customer_id = c.id
ORDER BY c.id, o.id;

-- 使用 LEFT JOIN 时，把筛选条件写在 ON 或 WHERE 中会影响结果
-- 列出所有客户及其金额超过 40 的订单，即使没有这样的订单也保留客户
SELECT c.name, o.id, o.total
FROM customers_example c
LEFT JOIN orders_example o ON o.customer_id = c.id AND o.total > 40
ORDER BY c.id;

-- 只列出有金额超过 40 的订单的客户。这里的 WHERE 让左连接产生了内连接的效果
SELECT c.name, o.id, o.total
FROM customers_example c
LEFT JOIN orders_example o ON o.customer_id = c.id
WHERE o.total > 40
ORDER BY c.id;
```

`ON` 子句指定连接条件，可以使用任意布尔表达式，常见写法是 `parent.id = child.parent_id`。`ON` 中的条件参与匹配。对于 `LEFT JOIN`，即使右表没有满足 `ON` 条件的行，左表的行也会保留。`WHERE` 中的条件则在连接*之后*筛选结果。因此，如果在 `LEFT JOIN` 后写 `WHERE child.col = 'x'`，右侧为 NULL 的未匹配行就会被过滤掉，实际效果等同于 `INNER JOIN`。

两侧连接列同名时，可以用 `USING (col)` 简写连接条件。例如，`USING (customer_id)` 的匹配条件等同于 `ON a.customer_id = b.customer_id`，不过连接结果只保留一列 `customer_id`，不会出现两列同名字段。

订单 3 的 `customer_id = 99`，但没有这个编号的客户。`INNER JOIN` 会过滤掉这条订单。`LEFT JOIN` 则会保留没有订单的客户 Bob 和 Carol。对比两次查询，可以看清两种连接分别保留了哪些行。

运行示例：

```bash
$ psql -f source/inner-and-left-join.sql postgres
...
 name  | order_id | total
-------+----------+-------
 Alice |        1 | 50.00
 Alice |        2 | 30.00
(2 rows)

 name  | order_id | total
-------+----------+-------
 Alice |        1 | 50.00
 Alice |        2 | 30.00
 Bob   |          |
 Carol |          |
(4 rows)
 ...
```

**常见误区**
- 在 `LEFT JOIN` 后写 `WHERE right_table.col = 'x'`，会把原本想保留的未匹配行也过滤掉。条件用于决定是否匹配时，写在 `ON` 中。要在连接之后筛选结果时，才写在 `WHERE` 中。
- 连接列没有索引时，规划器可能选择哈希连接或合并连接，并扫描整张表。通常应为外键列建立索引。
- 笛卡尔积导致结果行数激增。例如，用逗号列出多张表时漏写连接条件，会得到交叉连接的结果（`m × n` 行）。这类错误经常不会报错。
- 要统计每条父记录对应的子记录数，并保留数量为零的父记录，适合用 `LEFT JOIN ... GROUP BY`。请用 `count(child.id)`，这样没有匹配项时结果才是 0。用 `count(*)` 会把右侧全为 NULL 的那行也算进去。

**提示** 表别名要短且有意义。`customers_example c` 和 `orders_example o` 就比 `customers_example cs1` 和 `orders_example o1` 好读。许多编码规范建议从表名取一到三个字符作别名。

**动手练习** 把 `INNER JOIN` 改成 `LEFT JOIN`，看看 Carol 是否出现，以及她的订单列是否为 NULL。再试试上面两种筛选方式，确认只有一种保留了没有匹配订单的客户。最后尝试用 `USING` 改写 `SELECT * FROM customers_example c JOIN orders_example o ON o.customer_id = c.id;`。能直接改成 `SELECT * FROM customers_example c JOIN orders_example o USING (id);` 吗？不能，这样会拿客户编号去匹配订单编号。要先把真正用于连接的两列改成相同的名称，或另找两张连接列同名的表练习。

示例脚本 [inner-and-left-join.sql](../source/inner-and-left-join.sql)

下一章 [右连接与全外连接](30-right-and-full-join.md)

[返回目录](../README.md)
