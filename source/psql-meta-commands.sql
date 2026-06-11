-- Meta-commands run only in interactive psql. See the lesson markdown.
-- Here, we show the SQL equivalents for a few common meta-commands.

-- \l equivalent
SELECT datname FROM pg_database WHERE datistemplate = false ORDER BY datname;

-- \dn equivalent
SELECT nspname FROM pg_namespace WHERE nspname NOT LIKE 'pg_%' AND nspname <> 'information_schema' ORDER BY nspname;

-- \dt equivalent (tables in 'public')
SELECT tablename FROM pg_tables WHERE schemaname = 'public' ORDER BY tablename LIMIT 5;

-- \du equivalent
SELECT rolname, rolsuper, rolcanlogin FROM pg_roles ORDER BY rolname LIMIT 5;

-- \dx equivalent
SELECT extname, extversion FROM pg_extension ORDER BY extname;

-- Session info
SELECT current_database(), current_user, current_schema();
