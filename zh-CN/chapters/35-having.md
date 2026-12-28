# PostgreSQL 实例教程：用 HAVING 筛选分组

`WHERE` 在分组前逐行筛选，`HAVING` 在聚合计算完成后逐组筛选。想找“订单超过三笔的客户”，就用 `HAVING`，因为必须先统计订单数才能判断 `count(*) > 3`。想找“2024 年下过单的客户”，就用 `WHERE`，因为从每行订单都能判断下单年份。

**本章要点**
- 用 `HAVING` 筛选分组
- 区分 `WHERE`（逐行筛选）和 `HAVING`（逐组筛选）
- 在同一条查询中组合 `WHERE` 和 `HAVING`
- 在 `HAVING` 中使用聚合函数
- 为什么尽早在 `WHERE` 中筛选通常更快

```sql
-- 在 HAVING 中使用一个聚合条件
SELECT customer_id, count(*) AS order_count, sum(total) AS total_spent
FROM orders_example
GROUP BY customer_id
HAVING sum(total) > 30
ORDER BY customer_id;

-- 在 HAVING 中使用多个条件
SELECT customer_id, count(*) AS order_count, sum(total) AS total_spent
FROM orders_example
GROUP BY customer_id
HAVING count(*) >= 1 AND sum(total) > 30;

-- 先 WHERE 后 HAVING，先筛选行，再分组，最后筛选组
SELECT customer_id, count(*) AS order_count
FROM orders_example
WHERE total > 20                      -- 逐行筛选
GROUP BY customer_id
HAVING count(*) >= 1;                 -- 逐组筛选

-- 这里的 HAVING 不含聚合函数，语法正确，但用 WHERE 即可
SELECT customer_id
FROM orders_example
GROUP BY customer_id
HAVING customer_id > 50;              -- 这里可以直接用 WHERE
```

记住逻辑处理顺序，就容易区分这两个子句了。顺序为 `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY`。如果两种写法含义相同，用 `WHERE` 通常开销更小，因为需要分组的行更少。尽量把能提前判断的条件放进 `WHERE`。

`HAVING` 里可以直接写聚合条件，例如 `HAVING avg(amount) > 100` 和 `HAVING count(DISTINCT product_id) > 5`。`WHERE` 执行时还没有算出聚合结果，因此不能写这些条件。

最后一条查询虽然语法正确，但写法值得改进。在这里，用 `HAVING` 筛选分组列和用 `WHERE` 效果相同，逻辑上却更晚才判断。改用 `WHERE` 能更直接地让规划器利用索引。

运行示例需要用到连接一章创建的 `orders_example` 表。

```bash
$ psql -f source/having.sql postgres
 customer_id | order_count | total_spent
-------------+-------------+-------------
           1 |           2 |       80.00
(1 row)
 ...
```

**常见误区**
- `WHERE count(*) > 3` 会报错，因为 `WHERE` 不允许使用聚合函数。请用 `HAVING`。
- 如果只想按每行的 `amount` 筛选，就写 `WHERE amount > 100`。即使 `amount` 是分组列，`HAVING amount > 100` 可以执行，规划器也往往会改写它，但读者容易误解。
- `HAVING` 在 `GROUP BY` 之后执行，因此通常只能直接引用分组列，其他列应放在聚合函数里。
- 不要用 `HAVING` 替换 `count(*) FILTER (WHERE ...)` 中的 `WHERE`。`SELECT` 列表里的 `FILTER` 只控制某个聚合函数接收哪些行，`HAVING` 决定保留哪些组。

**提示** 要按某项聚合值选出前 N 组，可以组合 `GROUP BY`、`ORDER BY agg DESC` 和 `LIMIT N`，无需 `HAVING`。`HAVING` 适合判断“至少 3 笔”这样的条件，取“前 3 名”则要排序。

**动手练习** 把条件改为 `HAVING sum(total) < 50`，观察结果集如何变化。再换成按单笔金额筛选的 `WHERE total > 20 GROUP BY customer_id;`，观察参与分组的行减少后，计数如何变化。

示例脚本 [having.sql](../source/having.sql)

下一章 [标量子查询与 IN 子查询](36-scalar-and-in-subqueries.md)

[返回目录](../README.md)
