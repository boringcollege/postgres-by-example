-- Rolled back
BEGIN;
DROP TABLE IF EXISTS tx_demo;
CREATE TABLE tx_demo (id integer PRIMARY KEY, val text);
INSERT INTO tx_demo VALUES (1, 'a');
ROLLBACK;

SELECT count(*) FROM pg_tables WHERE tablename = 'tx_demo';

-- Committed
BEGIN;
CREATE TABLE tx_demo (id integer PRIMARY KEY, val text);
INSERT INTO tx_demo VALUES (1, 'a'), (2, 'b');
COMMIT;

SELECT * FROM tx_demo ORDER BY id;

-- Isolation level
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT count(*) FROM tx_demo;
COMMIT;

-- Aborted transaction
BEGIN;
INSERT INTO tx_demo VALUES (1, 'duplicate');
ROLLBACK;

DROP TABLE tx_demo;
