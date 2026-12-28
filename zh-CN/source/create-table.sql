-- 如果表已存在，先删除它，以便重复运行脚本
DROP TABLE IF EXISTS fruits;

-- 最简单的表，只有 id 和 name 两列
CREATE TABLE fruits (
  id   integer,
  name text
);

-- 确认当前模式中已有这张表
SELECT schemaname, tablename
FROM pg_tables
WHERE tablename = 'fruits';

-- 查看各列及其类型
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'fruits'
ORDER BY ordinal_position;
