# PostgreSQL 实例教程：psql 元命令

`psql` 的元命令也叫反斜杠命令，是快速浏览数据库的客户端快捷指令。它们由 psql 解释，既可以在交互会话中输入，也可以写入由 `psql -f` 读取的脚本。熟悉这些命令后，很多日常操作在终端里就能完成。

**本章要点**
- 用 `\l`、`\dt`、`\d`、`\df` 和 `\dn` 浏览数据库
- 用 `\?` 和 `\h` 查看帮助
- 用 `\x`、`\timing` 和 `\pset` 控制输出与格式
- 用 `\i`、`\o` 和 `\copy` 执行脚本或保存结果
- 通过 `~/.psqlrc` 自定义会话

```text
在 psql 中使用以下命令，右侧为说明。

浏览数据库
  \l                    列出数据库
  \c dbname             连接指定数据库
  \dn                   列出模式
  \dt                   列出当前搜索路径中可见的表
  \dt schema.*          列出指定模式中的表
  \dt *.*               列出所有模式中的表
  \d table              查看表的列、类型、索引和约束
  \d+ table             查看更详细的表信息，包括存储方式和注释
  \di                   列出索引
  \dv                   列出视图
  \dm                   列出物化视图
  \df pattern           列出名称匹配指定模式的函数
  \du                   列出角色（用户和组）
  \dx                   列出已安装的扩展

帮助
  \?                    列出所有元命令
  \h                    列出 SQL 命令
  \h SELECT             查看 SELECT 语法帮助

会话与输出
  \x                    切换扩展显示，每行显示一个字段
  \timing               切换查询计时
  \pset pager off       关闭分页器
  \pset format aligned  默认的对齐表格格式，也可选 csv 或 html
  \a                    切换非对齐模式。输出 CSV 可用 \pset format csv
  \o file               把查询结果写入文件，不加参数可关闭重定向

文件与脚本
  \i file.sql           在 psql 中执行 SQL 脚本
  \ir file.sql          以当前脚本所在目录为基准执行文件
  \copy table FROM 'file.csv' WITH (FORMAT csv, HEADER true)  在客户端导入
  \copy (SELECT ...) TO 'file.csv' WITH (FORMAT csv, HEADER true)  在客户端导出

编辑与退出
  \e                    用 $EDITOR 编辑上一条查询或编写新查询
  \ef function_name     用 $EDITOR 编辑函数定义
  \ev view_name         用 $EDITOR 编辑视图定义
  \q                    退出
```

执行 `psql -f script.sql` 时，psql 会处理文件中的元命令，并将 SQL 发给服务器。如果脚本还要供其他客户端执行，可以直接用 SQL 查询 `information_schema` 或 `pg_catalog`，本章配套脚本就采用了这种方式。

最常用的命令之一是 `\d table`，想看更多细节可以用 `\d+ table`。它们能列出列名、类型、默认值、索引、约束、外键和触发器，帮你快速了解表结构。

最实用的显示开关是 `\x`。如果一行有 30 列，默认的表格很难读。打开扩展显示后，每个字段单独占一行，格式为 `列名 | 值`。用 `\x auto` 可以在结果太宽、终端放不下时自动切换。

`\copy` 在客户端读写文件，带文件名的 SQL 命令 `COPY` 在服务器上读写文件。把本机的 CSV 导入远程 PostgreSQL 时，用 `\copy` 更方便。

运行本章配套的 SQL 脚本。

```bash
$ psql -f source/psql-meta-commands.sql postgres
 current_database
------------------
 postgres
(1 row)
 ...
```

**常见误区**
- 把 `\dt` 发给只接受 SQL 的客户端会报错。关键在于脚本是否由 psql 解释，文件扩展名并不能决定这一点。
- 不带参数的 `\d` 会列出当前搜索路径中可见的多种关系，输出可能很长。可以用 `\dt`、`\di`、`\dv` 等分别查看表、索引和视图。
- 别混淆 `\copy` 和 `COPY`。前者的相对路径以客户端当前目录为准，后者指定的文件由服务器访问。根据文件所在位置选择。
- psql 默认在启动会话时加载配置文件，错误的设置可能影响每次连接。可加 `-X` 暂时跳过启动文件，再修复配置。

**提示** 把常用设置保存在 `~/.psqlrc` 中。下面的配置依次设置提示符、历史记录条数、查询计时、空值显示方式和关键字补全时的大小写。

```text
\set PROMPT1 '%n@%/%R%# '
\set HISTSIZE 5000
\timing on
\pset null '∅'
\set COMP_KEYWORD_CASE upper
```

**动手练习** 用 `psql postgres` 开启交互会话，依次执行 `\dt`、`\d fruits`、`\df *agg*` 和 `\h SELECT`。用 `\x` 切换显示方式，执行 `SELECT * FROM pg_indexes LIMIT 1;` 查看效果。再依次输入 `\o out.txt`、`SELECT * FROM fruits;` 和 `\o`，把结果写入文件并关闭重定向。

示例脚本 [psql-meta-commands.sql](../source/psql-meta-commands.sql)

下一章 [用 COPY 批量导入与导出](57-copy.md)

[返回目录](../README.md)
