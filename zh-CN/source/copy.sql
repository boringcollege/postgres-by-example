-- 按 CSV 格式导出到 STDOUT
COPY (SELECT id, name FROM fruits ORDER BY id) TO STDOUT WITH (FORMAT csv, HEADER true);

-- 服务器端导入，保留注释，通常在 psql 中使用 \copy
-- COPY fruits FROM '/srv/data/fruits.csv' WITH (FORMAT csv, HEADER true);

-- 通过 psql 元命令在客户端导入
-- \copy fruits FROM '/Users/you/Desktop/fruits.csv' WITH (FORMAT csv, HEADER true)
