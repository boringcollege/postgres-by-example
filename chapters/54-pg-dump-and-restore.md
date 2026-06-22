# Postgres by Example: pg_dump and pg_restore

`pg_dump` is the standard PostgreSQL backup tool. It produces a consistent snapshot of a single database, either as a plain SQL script or as a custom binary archive. Its companion `pg_restore` reads the binary archives back. For full-cluster backups (`pg_dumpall`), per-tablespace data, and point-in-time recovery, PostgreSQL offers separate tools — but `pg_dump` covers the great majority of "back up my database" needs. It is what you reach for first.

**What you'll learn:**
- The two output formats (plain `.sql` and custom `.dump`)
- `pg_dump` and `pg_restore` flags worth memorizing
- Dumping schema only vs data only vs both
- Including/excluding specific tables or schemas
- Restoring in parallel for speed

**Setup.** These are shell commands, not SQL. Run them from your terminal. The source file for this lesson is a thin wrapper that documents the commands.

```bash
# Plain-text SQL dump (human-readable, runnable with psql)
pg_dump --dbname=postgres --format=plain --file=backup.sql

# Custom-format dump (compressed binary, restorable with pg_restore)
pg_dump --dbname=postgres --format=custom --file=backup.dump

# Schema only (DDL, no data) — useful for reproducing the shape of a database
pg_dump --schema-only --dbname=postgres --file=schema.sql

# Data only (no DDL)
pg_dump --data-only --dbname=postgres --file=data.sql

# Dump only specific tables (or use --exclude-table)
pg_dump --table=fruits --table=orders_example --dbname=postgres --file=subset.sql

# Dump only one schema
pg_dump --schema=app --dbname=postgres --file=app_schema.dump --format=custom

# Restore from a custom-format dump
pg_restore --dbname=postgres --jobs=4 --clean --if-exists backup.dump

# Restore a plain SQL dump
psql --dbname=postgres --file=backup.sql

# Dump every database in the cluster, plus roles and globals
pg_dumpall --file=cluster.sql
```

The **custom format** (`--format=custom` or `-Fc`) is what most teams use. It is compressed by default, supports parallel restore (`--jobs=N`), and lets you selectively restore individual objects (`pg_restore --list backup.dump` to inspect, then `--use-list` to pick what to restore). Plain format is easier to read and grep, but less flexible.

`pg_dump` always produces a *consistent* snapshot — it takes an `ACCESS SHARE` lock and uses a single repeatable-read transaction. Long-running dumps do not block writers in newer versions, but the dump's snapshot can be invalidated by a long-running concurrent transaction (rare).

For restoring, `--clean --if-exists` makes the restore idempotent: drop existing objects (if present) before recreating. Combined with `--jobs=4` (parallel), it is the fast, safe form for repopulating a development database from a dump.

For production backups, `pg_dump` is part of the strategy but not the whole story. *Continuous archiving* (`archive_mode = on`) plus base backups (`pg_basebackup`) give you point-in-time recovery. Cloud-managed PostgreSQL handles this transparently.

To run (this is a shell example — see the SQL file for the documented commands):

```bash
$ pg_dump --dbname=postgres --format=custom --file=backup.dump
$ pg_restore --dbname=postgres --clean --if-exists --jobs=4 backup.dump
```

**Common pitfalls:**
- `pg_dump` does *not* dump roles, tablespaces, or replication slots — those are cluster-wide. Use `pg_dumpall --globals-only` for them.
- Restoring into a database that already has the schema produces conflicts. Use `--clean --if-exists`, drop and recreate the database, or restore into an empty one.
- A plain SQL dump restored with `psql` does not stop on the first error by default — pass `-v ON_ERROR_STOP=1` to make it fail loud.
- Mismatched PostgreSQL versions: a dump from a newer server *can* be restored into an older one only if features used are compatible. Always dump with a `pg_dump` matching the target server's major version, or use the source server's version if going same-version.

**Tip:** `pg_dump -t my_table -Fc db | pg_restore -t my_table -d other_db` copies one table from one database to another in a single pipeline — no intermediate file. Handy for moving snapshots around.

**Try it:** Dump your scratch database, drop a table, then restore from the dump. Run `pg_restore --list backup.dump` to see the manifest of objects. Try `pg_restore --schema-only` to recreate just the structure on a fresh database.

Source: [pg-dump-and-restore.sql](../source/pg-dump-and-restore.sql)

Next: [Roles and GRANT](55-roles-and-grant.md)

**Home:** [Postgres by Example](https://github.com/boringcollege/postgres-by-example)
