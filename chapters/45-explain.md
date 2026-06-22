# Postgres by Example: EXPLAIN and Query Plans

`EXPLAIN` shows how PostgreSQL *plans* to execute a query — which indexes it would use, which join strategies, and how many rows it expects at each step. `EXPLAIN ANALYZE` actually runs the query and reports the *actual* row counts and timings alongside the estimates. The gap between estimate and actual tells you whether the planner's statistics are good, and tracking down slow queries means becoming fluent in reading these plans.

**What you'll learn:**
- Reading a query plan from the bottom up
- The difference between estimated and actual rows / time
- The most common node types: Seq Scan, Index Scan, Bitmap Heap Scan, Nested Loop, Hash Join, Merge Join, Sort, Aggregate
- `EXPLAIN ANALYZE`, `BUFFERS`, and other options
- When the estimate is "wildly off" and how to fix it

```sql
-- Plain EXPLAIN: estimates only
EXPLAIN SELECT * FROM orders_example WHERE customer_id = 1;

-- EXPLAIN ANALYZE: actually runs the query, shows real timing
EXPLAIN ANALYZE SELECT * FROM orders_example WHERE customer_id = 1;

-- With BUFFERS: how many pages came from cache vs. disk
EXPLAIN (ANALYZE, BUFFERS)
  SELECT c.name, count(*) AS orders
  FROM customers_example c
  LEFT JOIN orders_example o ON o.customer_id = c.id
  GROUP BY c.name
  ORDER BY orders DESC;

-- A more complex plan to study
EXPLAIN ANALYZE
  WITH spend AS (
    SELECT customer_id, sum(total) AS s FROM orders_example GROUP BY customer_id
  )
  SELECT c.name, s.s
  FROM customers_example c
  LEFT JOIN spend s ON s.customer_id = c.id
  ORDER BY s.s DESC NULLS LAST;
```

Read a plan from the *innermost, deepest* node upward. Each line is a step; child steps feed parents. The fields on each line tell you:

- **cost=startup..total** — planner's estimate, in arbitrary units. The first number is when the first row is ready; the second is when the last row is ready.
- **rows=N** — estimated row count.
- **width=N** — average row width in bytes.
- **actual time=startup..total ms** (with `ANALYZE`) — real timings, per *loop*.
- **rows=N actual** — real row counts.
- **loops=N** — how many times this node was executed (in nested loop joins, the inner side runs once per outer row).

Common scan types:

- **Seq Scan**: read the entire table. Fine on small tables; bad on large ones unless you really want every row.
- **Index Scan**: walk the index, fetch matching rows from the table. Best when few rows match.
- **Index Only Scan**: the index has all the columns the query needs — no table fetch.
- **Bitmap Heap Scan / Bitmap Index Scan**: build a bitmap of matching pages, then read them. Good when many rows match.

Join strategies:

- **Nested Loop**: for each outer row, look up matching inner rows. Fast for small outer + indexed inner.
- **Hash Join**: build a hash of the smaller side, probe with the larger. Fast for moderate-size joins.
- **Merge Join**: both sides sorted on the join key, walk in parallel. Best when both sides are already sorted (e.g. by indexes).

If `rows=N` (estimated) and `rows=M actual` are wildly different (orders of magnitude), the planner has stale or misleading statistics. Run `ANALYZE table` to refresh.

To run:

```bash
$ psql -f source/explain.sql postgres
                                  QUERY PLAN
-------------------------------------------------------------------------------
 Seq Scan on orders_example  (cost=0.00..1.04 rows=2 width=10)
   Filter: (customer_id = 1)
(2 rows)
 ...
```

**Common pitfalls:**
- Reading a plan top-to-bottom instead of bottom-up. The leaves are the actual data sources; everything above is a transformation.
- Trusting `cost=` literally. The numbers are unitless — they only matter relative to each other inside the same plan.
- `EXPLAIN ANALYZE` actually runs the query, including any `INSERT`/`UPDATE`/`DELETE`. To preview a write, wrap in a transaction and `ROLLBACK`: `BEGIN; EXPLAIN ANALYZE UPDATE ...; ROLLBACK;`.
- Tiny tables defeat optimization. Test on representative data; a Seq Scan over 10 rows means nothing.

**Tip:** Paste an `EXPLAIN ANALYZE` plan into <https://explain.depesz.com/> or <https://explain.dalibo.com/> for a color-coded visualization that highlights the slowest steps. Indispensable for production debugging.

**Try it:** Drop an index, run `EXPLAIN ANALYZE` and note the plan. Recreate it and re-run — observe the plan change. Then run a query with a join: `EXPLAIN ANALYZE SELECT ... FROM customers_example c JOIN orders_example o ON o.customer_id = c.id;` and identify the join strategy chosen.

Source: [explain.sql](../source/explain.sql)

Next: [BEGIN, COMMIT, ROLLBACK](46-begin-commit-rollback.md)

**Home:** [Postgres by Example](https://github.com/boringcollege/postgres-by-example)
