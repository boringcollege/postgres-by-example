-- 在练习副本中演示，避免清空 fruits
DROP TABLE IF EXISTS to_delete;
CREATE TABLE to_delete AS SELECT * FROM fruits;

-- 删除一行
DELETE FROM to_delete WHERE id = 1;

-- 删除名称在指定集合中的行
DELETE FROM to_delete WHERE name IN ('chestnut', 'damson');

-- 删除并返回被删除的行
DELETE FROM to_delete WHERE id = 5 RETURNING id, name;

-- 用 DELETE ... USING 根据另一张表中的数据删除行
DROP TABLE IF EXISTS keep;
CREATE TABLE keep (id integer);
INSERT INTO keep SELECT id FROM to_delete LIMIT 1;

DELETE FROM to_delete AS d USING keep k WHERE d.id = k.id;

SELECT * FROM to_delete ORDER BY id;

DROP TABLE to_delete;
DROP TABLE keep;
