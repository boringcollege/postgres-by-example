# PostgreSQL 实例教程：列类型与约束

实际建表时，除了为每列选择类型，通常还会添加*约束*，让数据库逐行执行数据校验。常用的列定义和约束包括 `NOT NULL`（列必须有值）、`DEFAULT`（未指定值时使用默认值）、`CHECK`（用布尔表达式校验数据）、`UNIQUE`、`PRIMARY KEY` 和 `REFERENCES`（外键）。后面会分别介绍，这里先把其中几种用在一张贴近实际业务的表里。

**本章要点**
- 在同一条 `CREATE TABLE` 语句中组合多种数据类型和约束
- 在列定义中写入 `DEFAULT` 和 `NOT NULL`
- 用 `CHECK` 约束落实业务规则
- 将 `current_timestamp` 设为 `timestamptz` 列的默认值
- 在系统目录中查看约束

```sql
DROP TABLE IF EXISTS products;

CREATE TABLE products (
  id          integer PRIMARY KEY,
  name        text NOT NULL,
  price       numeric(10, 2) NOT NULL CHECK (price >= 0),
  in_stock    boolean NOT NULL DEFAULT true,
  category    text DEFAULT 'misc',
  created_at  timestamptz NOT NULL DEFAULT current_timestamp,
  CONSTRAINT name_not_blank CHECK (length(trim(name)) > 0)
);

INSERT INTO products (id, name, price)              VALUES (1, 'Widget',    19.99);
INSERT INTO products (id, name, price, in_stock)    VALUES (2, 'Gadget',    49.99, false);
INSERT INTO products (id, name, price, category)    VALUES (3, 'Sprocket',  4.95, 'parts');

SELECT * FROM products ORDER BY id;

-- 查看表上的约束
SELECT conname, pg_get_constraintdef(oid) AS def
FROM pg_constraint
WHERE conrelid = 'products'::regclass
ORDER BY conname;
```

每条约束都让数据库替你守住一条数据规则。`NOT NULL` 保证列始终有值。`INSERT` 省略某列时，`DEFAULT` 提供默认值。`CHECK (expr)` 会拒绝 `expr` 为假的行，但结果为 NULL 时会放行。`PRIMARY KEY` 同时要求 `NOT NULL` 和 `UNIQUE`，还会创建索引。

约束可以像上面那样紧跟在列类型后面，写成*列级约束*，也可以在列清单之后写成*表级约束*。涉及多列的规则通常写成表级约束，例如 `CHECK (start_date < end_date)`。还可以用 `CONSTRAINT name CHECK (...)` 给约束命名，让报错信息更清楚。

`timestamptz NOT NULL DEFAULT current_timestamp` 常用来记录行的创建时间。数据库自动填写时间，内部按 UTC 存储，且不允许空值。

运行示例：

```bash
$ psql -f source/column-types-and-constraints.sql postgres
DROP TABLE
CREATE TABLE
INSERT 0 1
INSERT 0 1
INSERT 0 1
 id |   name   | price | in_stock | category |          created_at
----+----------+-------+----------+----------+-------------------------------
  1 | Widget   | 19.99 | t        | misc     | 2024-xx-xx xx:xx:xx.xxxxxx+00
  2 | Gadget   | 49.99 | f        | misc     | 2024-xx-xx xx:xx:xx.xxxxxx+00
  3 | Sprocket |  4.95 | t        | parts    | 2024-xx-xx xx:xx:xx.xxxxxx+00
(3 rows)
 ...
```

**常见误区**
- 忘记给必须有值的列加 `NOT NULL`。事后补加时要先填好已有的空值，大表还可能长时间被锁定。
- `CHECK` 表达式的结果为 `NULL` 时，该行可以通过校验。要拒绝空值，请同时使用 `NOT NULL` 和 `CHECK`。
- 把 `now()` 用作 `DEFAULT` 本身没问题，但在一个长事务中，每行得到的都是事务开始时间。通常这正合适。如果需要记录处理每行时的实际时间，请用 `clock_timestamp()`。
- 过去，在大表中新增带 `DEFAULT` 和 `NOT NULL` 的列会重写整张表。从 PostgreSQL 11 起，常量默认值可以避免重写，但使用易变函数作为默认值仍会导致重写。

**提示** 给约束起个名字。PostgreSQL 自动生成的名称虽然能用，却未必容易看懂。生产环境报错时，看到 `products_price_nonneg` 这样的名字，就能迅速定位到商品价格不能为负的规则。

**动手练习** 执行 `INSERT INTO products (id, name, price) VALUES (4, '   ', 5);`，看看 `name_not_blank` 如何拒绝只含空格的名称。再用 `INSERT INTO products (id, name, price) VALUES (5, 'Negative', -1);` 触发价格检查。最后给现有表添加约束，执行 `ALTER TABLE products ADD CONSTRAINT category_valid CHECK (category IN ('misc','parts','tools'));`。

示例脚本 [column-types-and-constraints.sql](../source/column-types-and-constraints.sql)

下一章 [用 ALTER TABLE 修改表，用 DROP 删除对象](18-alter-table-and-drop.md)

[返回目录](../README.md)
