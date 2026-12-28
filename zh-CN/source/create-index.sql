-- 单列 B 树索引
CREATE INDEX IF NOT EXISTS fruits_name_idx ON fruits (name);

-- 多列索引，列的顺序很重要
CREATE INDEX IF NOT EXISTS orders_customer_idx
  ON orders_example (customer_id, id);

-- 部分索引只包含符合条件的行，体积小，查询快。
CREATE INDEX IF NOT EXISTS tasks_open_idx
  ON tasks_example (id) WHERE done = false;

-- 表达式索引让使用 LOWER(email) 的查询也能利用索引。
DROP TABLE IF EXISTS people_example;
CREATE TABLE people_example (id integer PRIMARY KEY, email text);
INSERT INTO people_example VALUES (1, 'Alice@example.com'), (2, 'bob@example.com');
CREATE INDEX people_lower_email_idx ON people_example (lower(email));

SELECT * FROM people_example WHERE lower(email) = 'alice@example.com';

-- 列出表上的索引
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename IN ('fruits', 'orders_example', 'tasks_example', 'people_example')
ORDER BY tablename, indexname;
