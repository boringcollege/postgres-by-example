-- 列出部分非模板数据库。交互模式下可用 \l 查看数据库列表。
SELECT datname
FROM pg_database
WHERE datistemplate = false
ORDER BY datname
LIMIT 5;

-- 查看会话信息，了解当前用户、数据库和搜索路径中的当前模式
SELECT current_user, current_database(), current_schema();

-- 几个值得了解的服务器设置
SHOW timezone;
SHOW server_encoding;
