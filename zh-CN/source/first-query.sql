-- 最简单的查询，只用一个字面量，无需查表
SELECT 1;

-- 算术表达式和字符串表达式也可以省略 FROM
SELECT 2 + 3 AS sum, 'hello, postgres' AS greeting;

-- 查看 PostgreSQL 服务器版本
SELECT version();

-- 如果只需要版本号，这种写法更方便阅读
SHOW server_version;
