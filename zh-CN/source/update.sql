-- 更新一行中的一列
UPDATE fruits SET name = 'apricot' WHERE id = 1;

-- 更新一行中的一列
UPDATE fruits SET name = 'blueberry' WHERE id = 2;

-- 用 UPDATE ... FROM 从另一张表获取新值
DROP TABLE IF EXISTS price_changes_example;
CREATE TABLE price_changes_example (id integer, new_name text);
INSERT INTO price_changes_example VALUES (3, 'chestnut'), (4, 'damson');

UPDATE fruits AS f
SET    name = pc.new_name
FROM   price_changes_example pc
WHERE  f.id = pc.id;

DROP TABLE price_changes_example;

-- 返回更新过的行
UPDATE fruits
SET    name = name
WHERE  id = 5
RETURNING id, name;

SELECT * FROM fruits ORDER BY id LIMIT 5;
