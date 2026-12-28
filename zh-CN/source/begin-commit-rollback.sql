-- 演示回滚
BEGIN;
DROP TABLE IF EXISTS tx_demo;
CREATE TABLE tx_demo (id integer PRIMARY KEY, val text);
INSERT INTO tx_demo VALUES (1, 'a');
ROLLBACK;

SELECT count(*) FROM pg_tables WHERE tablename = 'tx_demo';

-- 演示提交
BEGIN;
CREATE TABLE tx_demo (id integer PRIMARY KEY, val text);
INSERT INTO tx_demo VALUES (1, 'a'), (2, 'b');
COMMIT;

SELECT * FROM tx_demo ORDER BY id;

-- 隔离级别
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT count(*) FROM tx_demo;
COMMIT;

-- 事务中止
BEGIN;
INSERT INTO tx_demo VALUES (1, 'duplicate');
ROLLBACK;

DROP TABLE tx_demo;
