# PostgreSQL 实例教程：全文检索

PostgreSQL 内置了全文检索功能，许多应用不必另外部署 Elasticsearch 或 Solr。它有两种核心类型，`tsvector` 存放解析并规范化后的文档，`tsquery` 表示解析后的搜索条件。为 `tsvector` 建立 GIN 索引，就能直接用 SQL 快速检索文本，还可以提取词干、按相关度排序，并为不同语言选择配置。

**本章要点**
- 使用 `to_tsvector` 和 `to_tsquery`
- 用 `@@` 判断文档是否匹配查询
- 选择 `english`、`simple` 等文本搜索配置
- 建立 GIN 索引加快检索
- 用 `ts_rank` 为结果评分

```sql
-- 准备示例数据
DROP TABLE IF EXISTS docs_fts;
CREATE TABLE docs_fts (
  id    bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  title text NOT NULL,
  body  text NOT NULL
);

INSERT INTO docs_fts (title, body) VALUES
  ('Postgres tips',    'PostgreSQL is a powerful relational database with full-text search built in.'),
  ('SQL joins',        'Inner joins keep matching rows; left joins keep all left rows.'),
  ('Indexing',         'B-tree indexes speed up equality and range queries. GIN indexes are great for arrays and text search.'),
  ('Cats',             'Cats are not databases. This sentence exists to add noise.');

-- to_tsvector 解析文本、规范化词语并去掉停用词
SELECT to_tsvector('english', 'PostgreSQL has powerful full-text search') AS v;

-- to_tsquery 把查询字符串转换为 tsquery
SELECT to_tsquery('english', 'powerful & search') AS q;

-- 用 @@ 判断文档是否匹配查询
SELECT title
FROM docs_fts
WHERE to_tsvector('english', title || ' ' || body) @@ to_tsquery('english', 'powerful & search');

-- websearch_to_tsquery 解析常见搜索框语法，如引号、OR 和减号
SELECT title
FROM docs_fts
WHERE to_tsvector('english', title || ' ' || body) @@ websearch_to_tsquery('english', 'index OR join -cats');

-- 添加 tsvector 生成列和 GIN 索引，加快大规模检索
ALTER TABLE docs_fts ADD COLUMN search_tsv tsvector
  GENERATED ALWAYS AS (to_tsvector('english', title || ' ' || body)) STORED;

CREATE INDEX docs_fts_search_idx ON docs_fts USING gin (search_tsv);

-- 按相关度排序
SELECT title, ts_rank(search_tsv, websearch_to_tsquery('english', 'database search')) AS rank
FROM docs_fts
WHERE search_tsv @@ websearch_to_tsquery('english', 'database search')
ORDER BY rank DESC;

DROP TABLE IF EXISTS docs_fts;
```

`to_tsvector('english', text)` 会把输入拆成词，转成小写，提取英语词干（例如把 `running` 和 `runs` 归为同一词干），并去掉 `the`、`a`、`is` 等停用词。返回的 `tsvector` 按顺序列出规范化后的词及其位置。`english`、`simple`、`german`、`russian` 等配置采用不同的词干提取和停用词规则。

`to_tsquery` 解析搜索表达式。`&` 表示“且”，`|` 表示“或”，`!` 表示“非”，`<->` 表示“紧接着”。`websearch_to_tsquery` 的语法更适合面向用户的搜索框，可以用双引号指定短语，用 `OR` 表示任选其一，用 `-` 排除词语。

`@@` 判断 `tsvector` 是否匹配 `tsquery`。在 `tsvector` 列上建立 GIN 索引后，PostgreSQL 就可以利用索引加速检索。示例中的生成列始终根据 `title || ' ' || body` 计算，无需触发器，也不用担心忘记更新。

运行以下命令。

```bash
$ psql -f source/full-text-search.sql postgres
DROP TABLE
CREATE TABLE
INSERT 0 4
                              v
---------------------------------------------------------------
 'built':9 'database':5 'full-text':7 'postgresql':1 'powerful':3 'relat':4 'search':8
(1 row)
 ...
```

**常见误区**
- 如果在 `WHERE` 里直接调用 `to_tsvector('english', ...)`，需要匹配的表达式索引才能加速这部分检索。也可以给生成列建索引并直接查询该列。
- 语言配置要和数据匹配。用 `to_tsvector('english', russian_text)` 处理俄语，无法正确提取俄语词干。
- `LIKE '%foo%'` 只匹配子串，不处理词干和停用词。缺少三元组索引时可能很慢。用自然语言搜索时，优先考虑全文检索。
- 数据包含多种语言时，可以把语言和文本一起保存，用相应的配置处理每条记录。

**提示** 只需匹配子串或模糊搜索时，可以用 `pg_trgm` 扩展。它提供基于字符三元组的相似度函数 `similarity(a, b)`，还提供能加速 `LIKE '%foo%'` 的索引，常与全文检索配合使用。

**动手练习** 在脚本删表之前多加几篇文档，试着搜索。用 `<->` 查询短语，例如 `to_tsquery('english', 'full <-> text')` 要求这两个词依次相邻。再加上 `ts_headline('english', body, query)`，突出显示每条结果中匹配的片段。

示例脚本 [full-text-search.sql](../source/full-text-search.sql)

下一章 [用 VACUUM 和 ANALYZE 维护数据库](53-vacuum-and-analyze.md)

[返回目录](../README.md)
