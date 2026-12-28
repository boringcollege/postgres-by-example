# PostgreSQL 实例教程：用 LIMIT 和 OFFSET 分页

`LIMIT n` 最多返回 `n` 行，`OFFSET m` 跳过结果中的前 `m` 行。将两者结合，就能实现常见的按页码分页。每页 `p` 行，从第 1 页算起，第 `k` 页的写法是 `LIMIT p OFFSET (k - 1) * p`。没有 `ORDER BY`，就无从定义哪些行排在前面，所以使用 `LIMIT` 和 `OFFSET` 时一定要明确排序。

**本章要点**
- 用 `LIMIT` 限制返回行数
- 用 `OFFSET` 跳过指定行数
- 了解不同分页方式及其开销
- 理解为什么偏移量分页在大表中效率不高
- 用键集分页（也叫游标分页）提高翻页效率

```sql
-- 按 id 排序，取前两行
SELECT * FROM fruits ORDER BY id LIMIT 2;

-- 跳过一行再取两行，得到第 2、3 行
SELECT * FROM fruits ORDER BY id LIMIT 2 OFFSET 1;

-- 每页 3 行，取第 2 页
SELECT * FROM fruits ORDER BY id LIMIT 3 OFFSET 3;

-- 键集分页，取 id > last_seen_id 的行
SELECT * FROM fruits WHERE id > 2 ORDER BY id LIMIT 2;
```

`LIMIT 2 OFFSET 1` 可以读作“跳过一行后取两行”。PostgreSQL 仍需计算前 `OFFSET + LIMIT` 行，再丢弃要跳过的行。假设每页 50 行，翻到第 10,000 页时，要跳过 499,950 行，再取 50 行，共处理 500,000 行。用偏移量查询前几页很方便，但越往后翻，开销就越大。

键集分页（也称**游标分页**或**定位分页**）把上一页最后看到的值作为筛选条件，如 `WHERE id > $last_id ORDER BY id LIMIT 50`。有合适的索引时，无论已经翻了多少页，都可以直接定位到下一批 50 行。通常会用主键索引或 `created_at, id` 上的联合索引。这种方式在生产系统中很常见。

运行示例（需先创建前面章节中的 `fruits` 表）：

```bash
$ psql -f source/limit-offset.sql postgres
 id |  name
----+--------
  1 | apple
  2 | banana
(2 rows)

 id |  name
----+--------
  2 | banana
  3 | cherry
(2 rows)
 ...
```

**常见误区**
- 单独使用 `LIMIT 10` 而不写 `ORDER BY`，返回的只是任意十行，每次执行还可能不同。记得排序。
- 排序键相同的两行可能在不同页面之间交换位置。加上能确定先后顺序的列（如 `ORDER BY created_at DESC, id DESC`），才能稳定分页。
- 偏移量越大，查询越慢。如果要在无限滚动的信息流里翻到第 1,000 页，建议改用键集分页。
- 在 `SELECT ... FOR UPDATE` 中使用 `OFFSET` 也需小心，跳过的行同样可能被锁定。需要分批处理时，按主键做键集分页更稳妥。

**提示** PostgreSQL 也接受 SQL 标准写法 `FETCH FIRST n ROWS ONLY`，等价于 `LIMIT n`。如果最后一名出现并列，`FETCH FIRST n ROWS WITH TIES` 会连同并列行一起返回，结果可能超过 `n` 行，很适合查询排名前 N 的记录。

**动手练习** 用 `SELECT id FROM fruits ORDER BY id DESC LIMIT 1 OFFSET 2;` 找出第三大的水果编号。再分别试试 `OFFSET 0`、`OFFSET 1` 等。最后改用键集分页，运行 `SELECT id FROM fruits WHERE id < (some_value) ORDER BY id DESC LIMIT 1`，把 `some_value` 换成上一页最后一个编号。

示例脚本 [limit-offset.sql](../source/limit-offset.sql)

下一章 [用 DISTINCT 去重](08-distinct.md)

[返回目录](../README.md)
