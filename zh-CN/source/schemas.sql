-- 创建一个模式，并在其中建表
CREATE SCHEMA IF NOT EXISTS app;

DROP TABLE IF EXISTS app.events_example;
CREATE TABLE app.events_example (
  id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  kind text NOT NULL,
  at   timestamptz NOT NULL DEFAULT current_timestamp
);

INSERT INTO app.events_example (kind) VALUES ('login'), ('logout');

-- 比较带模式名和不带模式名的访问方式
SELECT * FROM app.events_example ORDER BY id;

-- 将 app 加入搜索路径，省去每次都写模式名前缀的麻烦
SET search_path TO app, public;
SELECT * FROM events_example ORDER BY id;

SHOW search_path;

-- 列出各模式及其中的表
SELECT schemaname, tablename
FROM pg_tables
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY schemaname, tablename
LIMIT 10;

-- 将搜索路径改回 public
SET search_path TO public;
