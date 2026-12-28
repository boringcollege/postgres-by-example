-- 普通 EXPLAIN 只显示估算值
EXPLAIN SELECT * FROM orders_example WHERE customer_id = 1;

-- EXPLAIN ANALYZE 会实际执行查询并显示耗时
EXPLAIN ANALYZE SELECT * FROM orders_example WHERE customer_id = 1;

-- 用 BUFFERS 查看多少数据页命中缓存、多少需要读入
EXPLAIN (ANALYZE, BUFFERS)
  SELECT c.name, count(*) AS orders
  FROM customers_example c
  LEFT JOIN orders_example o ON o.customer_id = c.id
  GROUP BY c.name
  ORDER BY orders DESC;

-- 研究一个更复杂的执行计划
EXPLAIN ANALYZE
  WITH spend AS (
    SELECT customer_id, sum(total) AS s FROM orders_example GROUP BY customer_id
  )
  SELECT c.name, s.s
  FROM customers_example c
  LEFT JOIN spend s ON s.customer_id = c.id
  ORDER BY s.s DESC NULLS LAST;
