# PostgreSQL 实例教程：窗口函数

窗口函数利用与当前行相关的一组行，为每一行算出一个值。这组行由 `OVER (...)` 子句定义，称为**窗口**。`GROUP BY` 会把多行汇总成一行，窗口函数则保留每行的原始列，在旁边加上计算结果。排名、累计总额、移动平均、按百分位分组、与前一行比较，这些以往需要在应用中排序再遍历数据的任务，都很适合交给窗口函数。

**本章要点**
- 窗口函数的基本形式 `f() OVER (PARTITION BY ... ORDER BY ...)`
- 常用函数 `row_number`、`rank`、`dense_rank`、`lag`、`lead`、`sum`、`avg`、`first_value` 和 `last_value`
- `OVER` 中的分区和排序各有什么作用
- 用 `WINDOW name AS (...)` 复用窗口定义
- 用 `ROWS BETWEEN ... AND ...` 指定窗口帧

```sql
-- 在每个分区内分别给行编号和排名
SELECT customer_id, id AS order_id, total,
       row_number() OVER (PARTITION BY customer_id ORDER BY total DESC) AS rn,
       rank()       OVER (PARTITION BY customer_id ORDER BY total DESC) AS rnk
FROM orders_example
ORDER BY customer_id, rn;

-- 找出每位客户金额最高的一笔订单，只保留 rn = 1 的行
WITH ranked AS (
  SELECT *,
         row_number() OVER (PARTITION BY customer_id ORDER BY total DESC) AS rn
  FROM orders_example
)
SELECT customer_id, id, total FROM ranked WHERE rn = 1;

-- 用 lag 和 lead 查看分区内的上一行和下一行
SELECT customer_id, id, total,
       lag(total)  OVER (PARTITION BY customer_id ORDER BY id) AS prev_total,
       lead(total) OVER (PARTITION BY customer_id ORDER BY id) AS next_total
FROM orders_example
ORDER BY customer_id, id;

-- 计算累计总额（sum 也可以用作窗口函数）
SELECT customer_id, id, total,
       sum(total) OVER (PARTITION BY customer_id ORDER BY id) AS running_total
FROM orders_example
ORDER BY customer_id, id;

-- 复用窗口定义
SELECT id, total,
       sum(total) OVER w AS running,
       avg(total) OVER w AS running_avg
FROM orders_example
WINDOW w AS (PARTITION BY customer_id ORDER BY id)
ORDER BY customer_id, id;

-- 用窗口帧计算当前行及前两行的移动平均值
SELECT id, total,
       avg(total) OVER (
         PARTITION BY customer_id
         ORDER BY id
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ) AS trailing_avg
FROM orders_example
ORDER BY customer_id, id;
```

窗口定义由三部分组成。

1. **`PARTITION BY`** 把行划分成独立的分区。它类似 `GROUP BY`，但保留各分区里的每一行。
2. **`ORDER BY`** 在每个分区内排序。`row_number`、`lag` 和累计总额等计算都依赖这个顺序。
3. **窗口帧子句**（可选）用 `ROWS BETWEEN ... AND ...` 或 `RANGE BETWEEN ...` 指定当前行附近哪些行参与计算。排名函数忽略窗口帧。指定排序后，聚合函数默认从分区开头一直算到当前行及其所有排序值相同的行。

有并列时，`row_number`、`rank` 和 `dense_rank` 的区别就很明显了。`row_number` 始终按 1、2、3……连续编号，并列行之间的先后顺序不确定。`rank` 给出 1、2、2、4，并列后会跳号。`dense_rank` 给出 1、2、2、3，名次连续。

“每组选出前 N 行”是 `row_number` 的典型用法。按 `PARTITION BY group_col ORDER BY rank_col DESC` 编号，再在外层筛选 `rn = 1` 就能取每组的第一行，省去复杂的自连接和子查询。

运行示例需要用到 `orders_example` 表。

```bash
$ psql -f source/window-functions.sql postgres
 customer_id | order_id | total | rn | rnk
-------------+----------+-------+----+-----
           1 |        1 | 50.00 |  1 |   1
           1 |        2 | 30.00 |  2 |   2
          99 |        3 | 10.00 |  1 |   1
(3 rows)
 ...
```

**常见误区**
- `WHERE` 和 `HAVING` 中不能使用窗口函数，因为窗口函数在它们**之后**才计算。可以把查询放进 CTE 或子查询，再在外层筛选。
- `sum() OVER (ORDER BY ...)` 的默认窗口帧是 `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`。`ORDER BY` 值相同的行会一起计入累计值。如果希望严格逐行累加，用 `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`。
- 调用 `lag` 或 `lead` 时，记得在 `OVER` 中写 `ORDER BY`，否则就无法可靠地判断哪一行是上一行或下一行。
- 窗口函数通常需要对分区内的行排序。如果有匹配的 `(partition_col, order_col)` 索引，就可能省去排序步骤。

**提示** 要显示与上一行的差额，可以写 `total - lag(total) OVER (ORDER BY ...)`。要显示当前行占总额的百分比，可以写 `100.0 * total / sum(total) OVER ()`。这两个表达式都能替代自连接或子查询，读起来也很直观。

**动手练习** 加上 `ntile(4) OVER (ORDER BY total)`，按金额把订单分成数量尽可能相等的四组。再对按天记录的时间序列表使用 `lag(daily_total) OVER (ORDER BY day)`，比较今天和昨天的总额。最后试试 `first_value(total) OVER (PARTITION BY customer_id ORDER BY id)`，让每一行都显示该客户首笔订单的金额。

示例脚本 [window-functions.sql](../source/window-functions.sql)

下一章 [字符串函数与数值函数](40-string-and-numeric-functions.md)

[返回目录](../README.md)
