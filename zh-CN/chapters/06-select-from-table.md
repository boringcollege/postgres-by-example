# PostgreSQL 实例教程：用 SELECT 从表中查询

准备好 `fruits` 表中的数据后，就可以开始查询了。初次练习时，请先在练习库中依次运行 `psql -f source/create-table.sql postgres` 和 `psql -f source/insert.sql postgres`。注意第一个脚本会删除并重建同名表。`SELECT *` 返回所有列。如果列出具体的列名，就只返回这些列，并按书写顺序排列。除非加上 `ORDER BY`，否则结果行没有确定的顺序。今天看起来有序，明天就未必了。

**本章要点**
- 用 `SELECT * FROM table` 查询所有列
- 选择指定列并控制它们在结果中的顺序
- 结合使用 `SELECT`、`WHERE` 和 `ORDER BY`
- 理解为什么临时查询可以用 `SELECT *`，而在应用代码中使用它有风险
- 了解结果列名及其修改方法

```sql
-- 返回所有列，顺序与 CREATE TABLE 的定义一致
SELECT * FROM fruits ORDER BY id;

-- 按列出的顺序返回指定的列
SELECT name, id FROM fruits ORDER BY id;

-- 为输出列起别名
SELECT id AS fruit_id, name AS fruit_name FROM fruits ORDER BY id LIMIT 3;

-- 同时筛选和排序
SELECT id, name
FROM fruits
WHERE id BETWEEN 2 AND 4
ORDER BY name;

-- 统计行数
SELECT count(*) AS total FROM fruits;
```

请在运行 `create-table.sql` 和 `insert.sql` 后再运行本例。`SELECT *` 会按表中列的定义顺序返回所有列。显式列出列名可以完全控制结果的结构。如果应用代码按位置映射列，这一点尤其重要。`AS` 只重命名输出列，不会修改表。

`*` 和运算符两侧的空格通常可以省略，SQL 解析器对空白字符的要求很宽松。分多行写查询很常见，列数超过两列时尤其推荐这样做。

运行示例：

```bash
$ psql -f source/select-from-table.sql postgres
 id  |   name
-----+-----------
   1 | apple
   2 | banana
   3 | cherry
   4 | date
   5 | elderberry
 101 | fruit_1
 102 | fruit_2
 103 | fruit_3
(8 rows)

    name    | id
------------+-----
 apple      |   1
 banana     |   2
 ...
```

**常见误区**
- `SELECT * FROM big_table;` 会通过网络取回每一行的每一列，既慢又浪费资源。请只列出实际需要的列。
- 输出列名不保证唯一。`SELECT id, id FROM fruits` 的两列都叫 `id`，应用使用的数据库驱动可能无法妥善处理。
- 在应用代码中，建议明确写出列名。表新增列时，`SELECT *` 的结果结构也会改变，依赖特定列顺序或列数的代码可能因此出错。

**提示** 探索数据时，可以在 psql 中用 `\x` 切换到**扩展显示模式**，把每条记录的各列分行显示。这样查看列很多的记录会轻松得多。

**动手练习** 运行 `SELECT * FROM fruits WHERE id > 100;`，只查看批量生成的行。然后运行 `SELECT name FROM fruits ORDER BY name;`，按名称排序。最后试试 `SELECT id || ': ' || name AS label FROM fruits;`，用字符串拼接运算符 `||` 生成标签列。

示例脚本 [select-from-table.sql](../source/select-from-table.sql)

下一章 [用 LIMIT 和 OFFSET 分页](07-limit-offset.md)

[返回目录](../README.md)
