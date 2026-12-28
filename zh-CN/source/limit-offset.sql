-- 按 id 排序，取前两行
SELECT * FROM fruits ORDER BY id LIMIT 2;

-- 跳过一行再取两行，得到第 2、3 行
SELECT * FROM fruits ORDER BY id LIMIT 2 OFFSET 1;

-- 每页 3 行，取第 2 页
SELECT * FROM fruits ORDER BY id LIMIT 3 OFFSET 3;

-- 键集分页，取 id > last_seen_id 的行
SELECT * FROM fruits WHERE id > 2 ORDER BY id LIMIT 2;
