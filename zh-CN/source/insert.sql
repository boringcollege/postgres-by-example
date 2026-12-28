-- 每次插入一行（写法最直观，应用代码中通常够用）
INSERT INTO fruits (id, name) VALUES (1, 'apple');
INSERT INTO fruits (id, name) VALUES (2, 'banana');
INSERT INTO fruits (id, name) VALUES (3, 'cherry');

-- 一条语句插入多行（批量加载时快得多）
INSERT INTO fruits (id, name) VALUES
  (4, 'date'),
  (5, 'elderberry');

-- 用 INSERT ... SELECT 插入另一条查询返回的行
INSERT INTO fruits (id, name)
SELECT n + 100, 'fruit_' || n
FROM generate_series(1, 3) AS n;

-- 核对行数
SELECT count(*) AS row_count FROM fruits;
