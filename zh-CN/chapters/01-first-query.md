# PostgreSQL 实例教程：第一条查询

要快速确认 PostgreSQL 是否已配置好，可以运行一条不依赖任何表的查询。PostgreSQL 能直接计算表达式，因此 `SELECT` 不一定要带 `FROM`。利用这一点，一次就能确认三件事。服务器是否正在运行，客户端能否连接，以及服务器版本是否满足本教程的要求。

**本章要点**
- 用 `psql -f` 运行 SQL 文件
- 写出一条无需查表的最简 `SELECT` 语句
- 读懂 PostgreSQL 版本字符串
- 区分客户端版本和服务器版本

```sql
-- 最简单的查询，只用一个字面量，无需查表
SELECT 1;

-- 算术表达式和字符串表达式也可以省略 FROM
SELECT 2 + 3 AS sum, 'hello, postgres' AS greeting;

-- 查看 PostgreSQL 服务器版本
SELECT version();

-- 如果只需要版本号，这种写法更方便阅读
SHOW server_version;
```

`SELECT 1` 返回一行一列，值为整数 `1`。第二条查询（`SELECT 2 + 3, 'hello, postgres'`）说明，可以把表达式写在 `SELECT` 后面，PostgreSQL 会计算并返回结果。内置函数 `version()` 返回包含操作系统、编译器等信息的完整版本字符串，`SHOW server_version` 则只返回服务器版本号。如果连接时使用了较新或较旧的客户端，客户端版本（用 `psql --version` 查看）可能与服务器版本不同。

运行示例：

```bash
$ psql -f source/first-query.sql postgres
 ?column?
----------
        1
(1 row)

 sum | greeting
-----+-----------------
   5 | hello, postgres
(1 row)

                                                    version
------------------------------------------------------------------------------------------------------------------------------
 PostgreSQL 17.x on x86_64-pc-linux-gnu, compiled by gcc ...
(1 row)

 server_version
----------------
 17.x
(1 row)
```

你看到的版本字符串可能有所不同。只要输出与上面类似，就说明连接正常。

**常见误区**
- 遇到 *"could not connect to server"* 时，先检查数据库服务是否已启动。在 macOS 上可用 `brew services start postgresql`，在 Linux 上可用 `sudo systemctl start postgresql`，也可以按安装方式选择相应的启动命令。
- 遇到 *"role 'you' does not exist"* 时，数据库中缺少与操作系统用户名同名的角色。可在有权限访问该集群的终端中创建角色。原例使用 `createuser --superuser $(whoami)`，这会授予超级用户权限，仅适用于隔离的本地练习环境。
- 遇到 *"database 'postgres' does not exist"* 时，可能是安装时没有创建默认的 `postgres` 数据库（例如 macOS 上的某些 Homebrew 安装）。运行一次 `createdb postgres` 即可。也可以用 `createdb pbe` 创建数据库，然后在每条命令中指定数据库名 `pbe`。

**提示** 如果省略数据库名，`psql` 默认使用数据库用户名，通常与操作系统用户名相同。要明确指定 `postgres` 数据库，可以运行 `psql -f source/first-query.sql postgres`。也可以传入连接字符串，如 `psql 'postgres://user:pass@host:5432/dbname'`。

**动手练习** 运行 `psql -f source/first-query.sql` 并核对输出。然后用 `psql postgres` 进入交互模式，输入 `SELECT now();` 并按回车键。用 `\q` 退出。

示例脚本 [first-query.sql](../source/first-query.sql)

下一章 [psql 入门](02-psql-basics.md)

[返回目录](../README.md)
