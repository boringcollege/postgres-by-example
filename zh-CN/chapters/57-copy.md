# PostgreSQL 实例教程：用 COPY 批量导入与导出

`COPY` 是 PostgreSQL 批量导入和导出数据的命令。它在表与文件或标准输入输出之间传输数据，支持 CSV、文本和二进制格式。由于省去了不少逐行处理的开销，批量装载时通常比逐条 `INSERT` 快得多，有些场景能快 10 到 100 倍。导入大量数据时值得优先考虑。

**本章要点**
- 用 `COPY ... TO` 导出，用 `COPY ... FROM` 导入
- 区分服务器端的 `COPY` 与客户端的 `\copy`
- 了解 CSV 格式和 `HEADER`、`QUOTE`、`DELIMITER` 选项
- 通过 `STDIN` 和 `STDOUT` 以流的方式传输数据
- 理解 `COPY` 批量装载比逐条 `INSERT` 更快的原因

```sql
-- 按 CSV 格式导出到 STDOUT。通过 psql -f 运行时会显示在终端。
COPY (SELECT id, name FROM fruits ORDER BY id) TO STDOUT WITH (FORMAT csv, HEADER true);

-- 导出整张表
-- 此处保留注释，许多场景会改用 CREATE TABLE AS 或 pg_dump
-- COPY fruits TO STDOUT WITH (FORMAT csv, HEADER true);

-- 服务器端导入，文件路径必须可由服务器读取。
-- 通常只有能控制服务器文件系统时才会使用这种方式。
-- COPY fruits FROM '/srv/data/fruits.csv' WITH (FORMAT csv, HEADER true);

-- 客户端导入，由本机的 psql 读取文件。
-- 在 psql 交互会话中执行
-- \copy fruits FROM '/Users/you/Desktop/fruits.csv' WITH (FORMAT csv, HEADER true)

-- COPY 还能从 STDIN 读取数据流，驱动常用它批量导入。
-- 这里只展示命令，实际数据行将通过数据流紧随命令传入。
-- COPY fruits FROM STDIN WITH (FORMAT csv, HEADER true);
```

`COPY ... TO STDOUT` 把结果写入连接的输出流。用 `psql -f` 执行脚本时，默认可以直接在终端看到结果。临时导出很方便，也可以在终端用 `psql -f source/copy.sql postgres > out.csv` 把结果重定向到文件。

`COPY ... FROM <path>` 读取服务器上的文件。PostgreSQL 进程必须有权读取该文件，托管数据库通常不允许你直接操作服务器文件。psql 的 `\copy` 在本机读取文件，通过连接把数据传给服务器，底层使用的就是 `COPY FROM STDIN`。

应用程序批量导入时，多数驱动都提供流式接口，例如 psycopg2 的 `copy_from` 和 pgx 的 `CopyFrom`。几千行时就可能比批量 `INSERT` 更快，达到百万行时更值得考虑。

`COPY FROM` 会执行目标表上的插入触发器，也会检查 `CHECK` 约束和外键。如果想在写入正式表前先清洗或校验数据，可以先导入暂存表，再执行 `INSERT INTO real_table SELECT ...`。详见 [PostgreSQL 17 的 COPY 文档](https://www.postgresql.org/docs/17/sql-copy.html)。

运行以下命令。水果名称取决于你是否运行过更新数据的示例。

```bash
$ psql -f source/copy.sql postgres
id,name
1,apricot
2,blueberry
3,chestnut
4,damson
5,elderberry
101,fruit_1
102,fruit_2
103,fruit_3
```

**常见误区**
- 别混淆 `COPY` 和 `\copy`。前者指定服务器路径，使用服务器进程的权限，后者使用本机路径和权限。例如 `COPY ... FROM '~/file.csv'` 不会自动读取本机主目录下的文件，可能提示文件不存在或权限不足。
- 编码不一致时，CSV 可能出现乱码或 “invalid byte sequence” 错误。默认按客户端编码解释文件。可以用 `WITH (ENCODING 'utf8')` 明确指定文件编码，或提前转码。
- 字段中有换行符时，要正确引用字段并转义内部引号。`QUOTE` 和 `ESCAPE` 的默认值均为双引号（`"`），通常够用。
- 大量数据逐行检查约束可能很慢。可以先导入暂存表，去重并校验后再用 `INSERT ... ON CONFLICT` 写入目标表。

**提示** 向新表一次性导入海量数据时，可以先执行 `COPY`，之后再统一建立普通索引，避免逐行维护索引。对已有表先评估删除和重建索引的影响，保留主键及约束依赖的索引。可在同一事务内操作，失败时回滚。

**动手练习** 在终端执行 `psql -f source/copy.sql postgres > out.csv`，然后进入同一目录下的 psql 会话。先执行 `CREATE TEMP TABLE fruits_stage (id integer, name text);`，再另起一行执行 `\copy fruits_stage FROM 'out.csv' WITH (FORMAT csv, HEADER true)`。分别查询两张表的 `count(*)`，比较行数。

示例脚本 [copy.sql](../source/copy.sql)

[返回目录](../README.md)
