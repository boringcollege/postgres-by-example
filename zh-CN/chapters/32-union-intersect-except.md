# PostgreSQL 实例教程：集合运算（UNION、INTERSECT、EXCEPT）

集合运算以行为单位组合两个查询的结果。三种运算都要求两边的查询返回相同数量的列，且对应列的类型兼容。`UNION` 取并集，返回任一侧出现过的行并去重。`INTERSECT` 取交集，只返回两侧都出现的行。`EXCEPT` 取差集，只返回左侧有而右侧没有的行。三者都可以加 `ALL`，按出现次数处理重复行，省去单独去重的开销，通常更快。

**本章要点**
- `UNION` 与 `UNION ALL` 的区别和适用场景
- `INTERSECT` 与 `INTERSECT ALL`
- `EXCEPT` 与 `EXCEPT ALL`
- 组合多种集合运算及其优先级
- 哪些情况下 `UNION ALL` 的速度优势明显

```sql
-- UNION 对合并后的结果去重
SELECT 1 AS n UNION SELECT 2 UNION SELECT 1;

-- UNION ALL 保留重复行（无需为去重而排序或计算哈希，开销更小）
SELECT 1 AS n UNION ALL SELECT 1 UNION ALL SELECT 2;

-- INTERSECT 取两边都有的行
SELECT id FROM fruits WHERE id <= 3
INTERSECT
SELECT id FROM fruits WHERE id >= 2;

-- EXCEPT 取第一个查询有、第二个查询没有的行
SELECT id FROM fruits WHERE id <= 4
EXCEPT
SELECT id FROM fruits WHERE id >= 3;

-- 计算顺序上，INTERSECT 的优先级高于 UNION 和 EXCEPT。
-- 用括号明确指定计算顺序
(SELECT id FROM fruits WHERE id < 5)
UNION
(SELECT id FROM fruits WHERE id > 100);

-- ORDER BY 对合并后的结果排序，可用列序号或别名引用列
SELECT id AS n FROM fruits WHERE id < 3
UNION
SELECT id     FROM fruits WHERE id > 100
ORDER BY n;
```

`UNION` 通过对整行排序或计算哈希来去重，在 `EXPLAIN` 中能看到这一步的开销。如果确定输入不会产生重复行（例如筛选条件互斥，且各自结果也无重复），优先用 `UNION ALL`。查询数据量大时，性能差距可能很明显。

应用代码里较少用到 `INTERSECT` 和 `EXCEPT`，但它们很适合做分析，例如找出“既点击了 A 又点击了 B 的用户”或“目录 A 有而目录 B 没有的商品”。

集合运算处理的是**整行组成的集合**。输入中对应列的类型必须兼容，`int` 和 `text` 无法直接做并集运算。结果的列名取自第一个查询。

运行示例前，请先建好 `fruits` 表。

```bash
$ psql -f source/union-intersect-except.sql postgres
 n
---
 1
 2
(2 rows)

 n
---
 1
 1
 2
(3 rows)
 ...
```

**常见误区**
- 查询不会产生重复行时，用 `UNION` 会白白消耗 CPU 去重。除非可能出现重复行且需要去重，否则优先用 `UNION ALL`。
- 列数或类型不匹配会报错，例如 `SELECT id, name FROM t UNION SELECT id FROM t2`。可以用 `NULL::text` 补齐缺少的列，或调整两边的列使其对应。
- 集合运算后的 `ORDER BY` 针对**合并后的结果**，不能写带表名前缀的列名。可以用列序号（`ORDER BY 1`）或第一个查询中的别名。
- 和 `DISTINCT` 一样，`EXCEPT` 会把两个 NULL 视为相同。因此，如果两行对应位置都是 NULL，其他列也相同，左侧这行就会被剔除。这通常符合预期，但要记住这条规则。

**提示** 写到 `SELECT ... WHERE x = 1 UNION ALL SELECT ... WHERE x = 2 UNION ALL ...` 时，想想能否用一个 `WHERE x IN (1, 2, 3)` 解决。需要合并多个不同查询的结果时，再用集合运算。

**动手练习** 给 `fruits` 写两条 `WHERE` 条件不同的 `SELECT` 查询，用 `UNION` 合并。改成 `UNION ALL`，观察重复行数有没有变化。再试试用 `INTERSECT` 和 `EXCEPT` 组合这两个查询。

示例脚本 [union-intersect-except.sql](../source/union-intersect-except.sql)

下一章 [计数、求和与平均值](33-count-sum-avg.md)

[返回目录](../README.md)
