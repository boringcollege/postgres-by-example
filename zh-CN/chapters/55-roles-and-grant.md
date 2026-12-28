# PostgreSQL 实例教程：角色与授权

PostgreSQL 用“角色”统一表示用户和组。角色可以拥有登录权限（`LOGIN`），也可以成为其他角色的成员、拥有数据库对象或接受授权。`GRANT` 授予权限，`REVOKE` 收回权限。每个数据库对象都有所有者，其他角色可以直接或通过角色成员关系等途径获得权限。遵循最小权限原则，只授予每个角色完成工作所需的权限。

**本章要点**
- 创建可登录和不可登录的角色
- 授予和收回模式、表及列上的权限
- 理解容易遗漏的模式 `USAGE` 权限
- 用 `DEFAULT PRIVILEGES` 设置将来新建对象的默认权限
- 初步了解行级安全性（RLS）

```sql
-- 查看当前会话
SELECT current_user, session_user;

-- 创建角色，需要相应权限，权限不足时保留注释
-- CREATE ROLE app_read NOLOGIN;                                 -- 用作组的角色
-- CREATE ROLE alice LOGIN PASSWORD 'change-me' IN ROLE app_read;
-- CREATE ROLE app_write NOLOGIN;

-- 授予模式访问权限和表的读取权限
-- GRANT USAGE  ON SCHEMA public TO app_read;
-- GRANT SELECT ON ALL TABLES IN SCHEMA public TO app_read;

-- 当前角色以后在该模式中新建的表也向 app_read 授予 SELECT 权限
-- ALTER DEFAULT PRIVILEGES IN SCHEMA public
--   GRANT SELECT ON TABLES TO app_read;

-- 授予写入权限
-- GRANT app_read TO app_write;                          -- 通过继承，app_write 也可以读取
-- GRANT INSERT, UPDATE, DELETE ON fruits TO app_write;

-- 收回权限
-- REVOKE INSERT ON fruits FROM app_write;

-- 查看自己在表上的权限
SELECT grantee, privilege_type
FROM information_schema.role_table_grants
WHERE table_name = 'fruits' AND grantee = current_user;

-- 行级安全性，由策略决定每一行是否可见
-- 单独建表示范，避免修改 fruits 的权限
DROP TABLE IF EXISTS tenant_docs;
CREATE TABLE tenant_docs (
  id       integer PRIMARY KEY,
  tenant   text NOT NULL,
  content  text NOT NULL
);
INSERT INTO tenant_docs VALUES (1, 'acme', 'hello'), (2, 'globex', 'world');

ALTER TABLE tenant_docs ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation ON tenant_docs
  USING (tenant = current_setting('app.tenant', true));

-- 设置本次会话的租户并尝试查询
SET app.tenant TO 'acme';
SELECT * FROM tenant_docs;        -- 受策略约束的角色只看到 acme 的行

SET app.tenant TO 'globex';
SELECT * FROM tenant_docs;        -- 受策略约束的角色只看到 globex 的行

-- 清理
DROP POLICY IF EXISTS tenant_isolation ON tenant_docs;
DROP TABLE IF EXISTS tenant_docs;
```

表上的常用权限有 `SELECT`、`INSERT`、`UPDATE`、`DELETE`、`TRUNCATE`、`REFERENCES` 和 `TRIGGER`。模式上最重要的是 `USAGE`（可以引用模式内的对象）和 `CREATE`（可以创建新对象）。数据库级别则要关注 `CONNECT`、`CREATE` 和 `TEMPORARY`。

模式上的授权不会自动授予表权限。要读取 `public` 模式中的表，角色既需要对 `public` 的 `USAGE` 权限，也需要对表的 `SELECT` 权限。缺少前者时，常会看到 “permission denied for schema public”。

用 `ALTER DEFAULT PRIVILEGES` 可以解决新表没有授权的问题。针对创建对象的角色配置一次，以后该角色在指定范围内新建的表就会自动获得相应授权，无需每次再给只读角色授予查询权限。

行级安全性（RLS）能把访问控制细化到每一行。在表上执行 `ENABLE ROW LEVEL SECURITY`，然后用 `CREATE POLICY` 定义筛选条件。受策略约束的角色执行 `SELECT * FROM tenant_docs` 时，只会看到当前策略允许的行。这里的 `app.tenant` 可以自行设置，仅用于演示，不能单独作为生产环境中可信的租户身份依据。

创建角色和授权需要相应权限，示例默认注释了这些操作。表所有者通常绕过 RLS，超级用户和带有 `BYPASSRLS` 的角色也会绕过策略。因此直接运行脚本时，两次查询可能都返回两行。要观察过滤效果，可在独立练习库中分段执行。用有权限的账号创建 `app_read`，在创建策略后执行 `GRANT USAGE ON SCHEMA public TO app_read;`、`GRANT SELECT ON tenant_docs TO app_read;` 和 `SET ROLE app_read;`，再执行两组设置和查询。清理前执行 `RESET ROLE;`。

```bash
$ psql -f source/roles-and-grant.sql postgres
 current_user | session_user
--------------+--------------
 your_user    | your_user
(1 row)
 ...
```

**常见误区**
- 遗漏 `GRANT USAGE ON SCHEMA public` 时，即使角色对所有表都有 `SELECT` 权限，也可能无法查询。
- 只给已有表授权而不配置默认权限，应用后续创建的新表可能无法被只读角色访问。
- `SECURITY DEFINER` 函数如果使用不受信任的搜索路径，可能导致越权。要显式设置安全的 `search_path`，参见[第 50 章](50-functions-and-plpgsql.md)。
- 示例中的 `CREATE ROLE ... PASSWORD 'plain'` 会暴露明文密码。请勿把真实密码写进脚本。可在 psql 中用 `\password` 设置密码，生产环境使用 SCRAM 认证。

**提示** 常见做法是分设三个角色。让 `app_owner` 拥有对象并执行迁移，给 `app_read` 只读权限，供分析和只读副本使用，再给 `app_write` 读写权限，供应用使用。

**动手练习** 用具备管理权限的账号创建一个可登录角色，只授予它访问模式及查询 `fruits` 的权限。用 `psql -U newrole postgres` 重新连接，确认可以读取但无法写入。再给表启用 RLS，添加策略，观察通过 `SET` 改变设置后查询结果如何变化。

示例脚本 [roles-and-grant.sql](../source/roles-and-grant.sql)

下一章 [psql 元命令](56-psql-meta-commands.md)

[返回目录](../README.md)
