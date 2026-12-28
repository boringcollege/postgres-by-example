-- 元命令由 psql 解释，既能交互执行，也能通过 psql -f 执行。详见本章正文。
-- 下面用 SQL 实现几个常用元命令的部分功能。

-- 类似 \l
SELECT datname FROM pg_database WHERE datistemplate = false ORDER BY datname;

-- 类似 \dn
SELECT nspname FROM pg_namespace WHERE nspname NOT LIKE 'pg_%' AND nspname <> 'information_schema' ORDER BY nspname;

-- 类似 \dt，只列出 public 模式中的表
SELECT tablename FROM pg_tables WHERE schemaname = 'public' ORDER BY tablename LIMIT 5;

-- 类似 \du
SELECT rolname, rolsuper, rolcanlogin FROM pg_roles ORDER BY rolname LIMIT 5;

-- 类似 \dx
SELECT extname, extversion FROM pg_extension ORDER BY extname;

-- 查看会话信息
SELECT current_database(), current_user, current_schema();
