# PostgreSQL 实例教程

[English](../README.md) · [第一章](chapters/01-first-query.md) · [示例脚本](source/)

[PostgreSQL](https://www.postgresql.org/) 是一款免费、开源、支持 ACID 事务的关系型数据库。它可靠、功能丰富、遵循 SQL 标准，也便于扩展，因此成了许多新应用的首选。学习时建议随手打开 [PostgreSQL 官方文档](https://www.postgresql.org/docs/17/)，遇到不熟悉的语法就查一查。

《Postgres by Example》用带注释的 SQL 示例带你入门。每章只需几分钟就能读完，还配有一个可运行的 `.sql` 文件。从第一条查询开始，你会逐步学会数据建模、查询、建立索引、管理事务、编写存储函数和日常维护。

## 开始练习

建议使用 PostgreSQL 14 或更高版本。本书以 PostgreSQL 17 为准，涉及特定版本的功能会在相应章节说明。例如，从 13 版起内置了 `gen_random_uuid()`，从 15 版起支持 `MERGE`。先用系统服务管理工具（如 `brew services start postgresql` 或 `sudo systemctl start postgresql`）启动服务。独立集簇也可以用 `pg_ctl start` 启动。确认能用命令行客户端 `psql` 连接后再开始。

**请使用独立的练习库。** 部分脚本会删除同名表、修改数据或重建对象。从仓库根目录进入中文版，创建练习库并执行第一条查询。

```bash
cd zh-CN
createdb pbe
psql -f source/first-query.sql pbe
```

除非另有说明，各章的命令都在 `zh-CN/` 下运行。示例沿用原书的数据库名 `postgres`，使用练习库时请将命令中的数据库名换成 `pbe`。每章先读说明，再运行 `psql -f source/<脚本名>.sql pbe`，对照示例输出。最后试试“动手练习”，改写几行 SQL，观察结果怎么变。

**读到第 06 章时**，先借用第 16、24 章的脚本准备水果表。之后按目录学习，到第 16 章时会重新建表。跳读时也可按需准备数据。

```bash
psql -f source/create-table.sql pbe
psql -f source/insert.sql pbe
```

第 29 章的 [连接示例](source/inner-and-left-join.sql) 会重建客户表和订单表。后续多章沿用这些数据。重复执行脚本或改变学习顺序时，行数和金额可能不同。第 46 章故意插入重复主键，演示如何回滚出错的事务。

## 目录

### 快速入门
* [01 第一条查询](chapters/01-first-query.md)
* [02 psql 入门](chapters/02-psql-basics.md)

### 查询
* [03 SELECT 基础](chapters/03-select-basics.md)
* [04 用 WHERE 筛选行](chapters/04-where.md)
* [05 用 ORDER BY 排序](chapters/05-order-by.md)
* [06 用 SELECT 从表中查询](chapters/06-select-from-table.md)
* [07 用 LIMIT 和 OFFSET 分页](chapters/07-limit-offset.md)
* [08 用 DISTINCT 去重](chapters/08-distinct.md)
* [09 理解 NULL](chapters/09-nulls.md)
* [10 表达式](chapters/10-expressions.md)

### 数据类型
* [11 数值类型](chapters/11-numeric-types.md)
* [12 文本类型](chapters/12-text-types.md)
* [13 布尔值与日期时间](chapters/13-boolean-and-dates.md)
* [14 UUID 与 JSONB](chapters/14-uuid-jsonb.md)
* [15 数组与枚举类型](chapters/15-arrays-and-enum.md)

### 数据定义（DDL）
* [16 用 CREATE TABLE 建表](chapters/16-create-table.md)
* [17 列类型与约束](chapters/17-column-types-and-constraints.md)
* [18 用 ALTER TABLE 修改表，用 DROP 删除对象](chapters/18-alter-table-and-drop.md)
* [19 主键与唯一约束](chapters/19-primary-keys-and-unique.md)
* [20 外键与 REFERENCES](chapters/20-foreign-keys.md)
* [21 非空约束与默认值](chapters/21-not-null-and-default.md)
* [22 标识列与序列](chapters/22-identity-and-sequences.md)
* [23 模式与 search_path](chapters/23-schemas.md)

### 数据操作（DML）
* [24 用 INSERT 插入数据](chapters/24-insert.md)
* [25 处理插入冲突（UPSERT）](chapters/25-upsert.md)
* [26 用 UPDATE 更新数据](chapters/26-update.md)
* [27 用 DELETE 删除数据](chapters/27-delete.md)
* [28 用 RETURNING 返回变更结果](chapters/28-returning.md)

### 连接与集合运算
* [29 内连接与左连接](chapters/29-inner-and-left-join.md)
* [30 右连接与全外连接](chapters/30-right-and-full-join.md)
* [31 自连接](chapters/31-self-join.md)
* [32 集合运算（UNION、INTERSECT、EXCEPT）](chapters/32-union-intersect-except.md)

### 聚合与分组
* [33 计数、求和与平均值](chapters/33-count-sum-avg.md)
* [34 用 GROUP BY 分组](chapters/34-group-by.md)
* [35 用 HAVING 筛选分组](chapters/35-having.md)

### 子查询与公用表表达式
* [36 标量子查询与 IN 子查询](chapters/36-scalar-and-in-subqueries.md)
* [37 EXISTS 与派生表](chapters/37-exists-and-derived-tables.md)
* [38 公用表表达式（WITH）](chapters/38-cte.md)
* [39 窗口函数](chapters/39-window-functions.md)

### 函数与运算符
* [40 字符串函数与数值函数](chapters/40-string-and-numeric-functions.md)
* [41 日期函数与 COALESCE](chapters/41-date-functions-and-coalesce.md)
* [42 CASE 条件表达式](chapters/42-case.md)

### 索引与执行计划
* [43 用 CREATE INDEX 创建索引](chapters/43-create-index.md)
* [44 何时该建索引](chapters/44-when-to-index.md)
* [45 用 EXPLAIN 阅读执行计划](chapters/45-explain.md)

### 事务
* [46 事务的开始、提交与回滚](chapters/46-begin-commit-rollback.md)
* [47 保存点](chapters/47-savepoints.md)

### 视图
* [48 用 CREATE VIEW 创建视图](chapters/48-create-view.md)
* [49 物化视图](chapters/49-materialized-views.md)

### 存储逻辑
* [50 函数与 PL/pgSQL](chapters/50-functions-and-plpgsql.md)
* [51 触发器](chapters/51-triggers.md)

### 搜索
* [52 全文检索](chapters/52-full-text-search.md)

### 维护与运维
* [53 用 VACUUM 和 ANALYZE 维护数据库](chapters/53-vacuum-and-analyze.md)
* [54 用 pg_dump 和 pg_restore 备份与恢复](chapters/54-pg-dump-and-restore.md)

### 安全
* [55 角色与授权](chapters/55-roles-and-grant.md)

### 实用工具
* [56 psql 元命令](chapters/56-psql-meta-commands.md)
* [57 用 COPY 批量导入与导出](chapters/57-copy.md)

---

## 参与贡献

发现错别字、可以讲得更清楚的地方，或想补充新主题？欢迎提交议题或拉取请求，详见[贡献指南](CONTRIBUTING.md)。我们希望每章都简短、准确、可以动手验证，让初学者容易上手，同时保留重要的技术细节。

原作者为 [Dariush Abbasi](https://github.com/dariubs)。本简体中文版译自 [Postgres by Example](https://github.com/boringcollege/postgres-by-example)，翻译了正文与示例注释，并对部分操作步骤、技术说明和章节导航做了校正。原作和译文均采用 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 许可，详见[许可证原文](../LICENSE)。
