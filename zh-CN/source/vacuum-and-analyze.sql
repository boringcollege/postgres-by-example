-- 各表的自动清理统计信息
SELECT relname, n_live_tup, n_dead_tup,
       last_vacuum, last_autovacuum,
       last_analyze, last_autoanalyze
FROM pg_stat_user_tables
WHERE schemaname = 'public'
ORDER BY n_dead_tup DESC
LIMIT 5;

-- 手动执行 VACUUM 和 ANALYZE
VACUUM (VERBOSE) fruits;
ANALYZE VERBOSE fruits;

-- 合并执行
VACUUM ANALYZE fruits;

-- 规划器统计信息
SELECT attname, n_distinct, most_common_vals, most_common_freqs
FROM pg_stats
WHERE schemaname = 'public' AND tablename = 'fruits';
