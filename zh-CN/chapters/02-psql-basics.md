# PostgreSQL 实例教程：psql 入门

`psql` 是 PostgreSQL 官方提供的命令行客户端。它速度快、能运行脚本，随 PostgreSQL 一起提供，许多专业用户在打开图形界面前就会先用它。使用时可以选择批处理模式（`psql -f file.sql`）运行脚本，也可以进入交互模式（`psql`），逐条输入 SQL 和元命令。本章介绍基本操作，后续章节会介绍更多元命令。

**本章要点**
- 掌握 `psql` 的文件执行模式和交互模式
- 查看当前会话的用户、数据库和模式（schema）
- 区分 SQL 语句与 `psql` 元命令
- 用 `\?` 查看元命令帮助，用 `\h` 查看 SQL 帮助

```sql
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
```

`pg_database` 是 PostgreSQL 的**系统目录**之一。系统目录是一组可供查询的内部表。过滤条件 `datistemplate = false` 会隐藏 `template0` 和 `template1` 等模板数据库，新数据库可以从这些模板复制而来。排查连接或权限问题时，常常需要用 `current_user`、`current_database()` 和 `current_schema()` 确认会话身份及所在位置。`SHOW` 可显示运行时参数，这些参数可以在服务器、数据库、角色或会话级别设置。

使用 `psql` 交互操作时，还可以输入由客户端在本地解释的**元命令**（也叫**反斜杠命令**）。

```text
\l         列出数据库
\c db      连接到数据库 db
\dt        列出当前搜索路径中可见的表
\d table   查看表结构（列、类型、索引）
\dn        列出模式
\df        列出函数
\du        列出角色（用户或组）
\timing    打开或关闭查询计时
\x         切换扩展显示模式（适合列很多的行）
\?         查看元命令帮助
\h SELECT  查看 SELECT 命令的帮助，也可替换为其他 SQL 命令
\q         退出
```

元命令由 `psql` 客户端解释，服务器不会直接执行它们。用 `psql -f` 读取 `.sql` 文件时，客户端同样可以处理其中的元命令。

运行示例：

```bash
$ psql -f source/psql-basics.sql postgres
       datname
--------------------
 postgres
(1 row)

 current_user | current_database | current_schema
--------------+------------------+----------------
 your_user    | postgres         | public
(1 row)

 TimeZone
----------
 UTC
(1 row)

 server_encoding
-----------------
 UTF8
(1 row)
```

**常见误区**
- 脚本中使用元命令时，要留意由谁执行。`psql -f` 能识别文件中的 `\dt`，直接把脚本作为 SQL 发给服务器的工具则无法识别。要兼容这类工具，可以查询 `pg_catalog` 或 `information_schema` 来取得同类信息。
- 不要混淆 `current_user` 和 `session_user`。执行 `SET ROLE` 后，`current_user` 是当前生效的角色，`session_user` 通常仍是最初登录的用户。
- 如果数据库使用 UTF-8 而终端使用其他编码，就可能出现乱码。把 `client_encoding` 设成与终端一致的编码。

**提示** 把 `\set PROMPT1 '%n@%/%R%# '` 加入 `~/.psqlrc`，让提示符显示用户名、数据库名和输入状态。若还想显示事务状态，可在提示符中加入 `%x`。用 `\e` 可在 `$EDITOR` 指定的编辑器中编辑上一条查询。调优查询时，可以用 `\timing on` 开启计时。

**动手练习** 用 `psql postgres` 启动交互会话，依次执行 `\l`、`\dt`、`\d pg_database`，最后用 `\q` 退出。再试试 `\dt pg_catalog.*`，比较不同模式中列出的表。

示例脚本 [psql-basics.sql](../source/psql-basics.sql)

下一章 [SELECT 基础](03-select-basics.md)

[返回目录](../README.md)
