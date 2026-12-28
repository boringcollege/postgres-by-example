# PostgreSQL 实例教程：用 pg_dump 和 pg_restore 备份与恢复

`pg_dump` 是 PostgreSQL 的标准逻辑备份工具。它为单个数据库生成一致的快照，可以输出成纯文本 SQL 脚本，也可以保存为自定义格式的二进制归档。配套的 `pg_restore` 能读取归档并恢复数据。整个集簇的逻辑备份可以用 `pg_dumpall`。涉及表空间文件或按时间点恢复时，还需要其他工具。一般要备份单个数据库，可以先考虑 `pg_dump`。

**本章要点**
- 区分纯文本 `.sql` 和自定义格式 `.dump`
- 掌握 `pg_dump` 和 `pg_restore` 的常用选项
- 选择只导出结构、只导出数据或两者都导出
- 包含或排除指定表或模式
- 通过并行恢复提高速度

**准备工作** 以下命令在终端中执行。本章的 SQL 文件只在注释中列出命令。请按需逐条运行，把目标库换成可丢弃的练习库。两条恢复命令分别对应不同格式，不能对同一个库依次照抄，尤其要注意 `--clean` 会删除已有对象。

```bash
# 纯文本 SQL 备份，可直接阅读并用 psql 执行
pg_dump --dbname=postgres --format=plain --file=backup.sql

# 自定义格式备份，可用 pg_restore 恢复的二进制归档
pg_dump --dbname=postgres --format=custom --file=backup.dump

# 只导出结构（DDL），便于复现数据库结构
pg_dump --schema-only --dbname=postgres --file=schema.sql

# 只导出数据，不含 DDL
pg_dump --data-only --dbname=postgres --file=data.sql

# 只导出指定表，也可用 --exclude-table 排除表
pg_dump --table=fruits --table=orders_example --dbname=postgres --file=subset.sql

# 只导出一个模式
pg_dump --schema=app --dbname=postgres --file=app_schema.dump --format=custom

# 从自定义格式备份恢复
pg_restore --dbname=postgres --jobs=4 --clean --if-exists backup.dump

# 恢复纯文本 SQL 备份
psql --dbname=postgres --file=backup.sql

# 导出集簇中所有数据库以及角色等全局对象
pg_dumpall --file=cluster.sql
```

常用的**自定义格式**（`--format=custom` 或 `-Fc`）通常默认压缩，支持并行恢复（`--jobs=N`），也能选择要恢复的对象。先用 `pg_restore --list backup.dump` 查看目录，再用 `--use-list` 指定清单。纯文本格式更方便直接阅读和用 grep 搜索，但恢复方式不够灵活。

`pg_dump` 使用一致的快照。普通单连接导出在可重复读事务中运行，并对表获取 `ACCESS SHARE` 锁。即使导出耗时很长，通常也不会阻塞普通写入，但可能与需要强锁的并发结构变更发生冲突。

恢复时，`--clean --if-exists` 会先删除归档中对应的已有对象再重建。要用备份重新填充开发库，可以配合 `--jobs=4` 并行恢复。执行前一定要核对目标库。

生产备份通常还需要考虑连续归档（启用 `archive_mode = on` 并配置归档方式），结合基础备份（`pg_basebackup`）才能按时间点恢复。托管数据库可能提供相应功能，要确认是否启用以及保留期限。

在终端中运行以下示例。完整命令可查看本章脚本中的注释。

```bash
$ pg_dump --dbname=postgres --format=custom --file=backup.dump
$ pg_restore --dbname=postgres --clean --if-exists --jobs=4 backup.dump
```

**常见误区**
- `pg_dump` 不导出角色、表空间定义或复制槽。用 `pg_dumpall --globals-only` 可以导出角色和表空间定义。复制槽需要单独处理。
- 在已有相同结构的数据库里恢复容易发生冲突。优先恢复到空库。确认目标数据可以舍弃时，也可以使用 `--clean --if-exists` 或重建目标库。
- 用 `psql` 恢复纯文本备份时，遇到错误默认仍会继续。加上 `-v ON_ERROR_STOP=1` 可在第一次出错时停止。
- 注意版本兼容性。`pg_dump` 不支持导出比自身主版本更新的服务器。相同版本间迁移可使用源服务器对应的工具，升级时通常选用目标版本的工具。从新版本恢复到旧版本没有兼容保证。

**提示** 用 `pg_dump -t my_table -Fc db | pg_restore -t my_table -d other_db` 可以通过管道把一张表从一个库复制到另一个库，省去中间文件。记得检查目标库是否具备所需依赖。

**动手练习** 备份一个可丢弃的练习库，删除其中一张表，再从备份恢复。用 `pg_restore --list backup.dump` 查看对象清单。最后试试 `pg_restore --schema-only`，在空库中只重建结构。

示例脚本 [pg-dump-and-restore.sql](../source/pg-dump-and-restore.sql)

下一章 [角色与授权](55-roles-and-grant.md)

[返回目录](../README.md)
