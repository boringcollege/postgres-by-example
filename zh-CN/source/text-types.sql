-- text 无需指定长度上限，建议优先使用
SELECT 'hello'::text AS t, length('hello'::text) AS chars;

-- varchar(n) 类似于 text，但会限制最大长度
SELECT 'hi'::varchar(10) AS v, length('hi'::varchar(10)) AS chars;

-- char(n) 长度固定，不足时用空格补齐
SELECT 'ab'::char(5) AS c, length('ab'::char(5)) AS chars, '|' || 'ab'::char(5) || '|' AS padded;

-- 比较 char_length 和 octet_length 处理多字节文本时的结果
SELECT char_length('café') AS chars, octet_length('café') AS bytes;

-- 初识排序规则，按字节顺序排序
SELECT * FROM (VALUES ('apple'), ('Banana'), ('cherry')) AS t(name)
ORDER BY name COLLATE "C";
