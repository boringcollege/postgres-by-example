# 参与《PostgreSQL 实例教程》的编写

感谢你愿意参与！这是一套面向初学者的 PostgreSQL 教程。你可以改进讲解、修正示例或补充主题。

## 提交流程

1. 在 GitHub 上派生（Fork）本仓库。
2. 用 `git checkout -b my-improvement` 创建分支。
3. 按下方指南修改内容。
4. 提交拉取请求（PR），清楚说明改动及验证方式。

## 编写指南

### 章节内容

语气友好直接。让初学者能跟上，也尊重有经验的读者。每章应包含以下内容。

- **引言** 说明概念的用途、适用场景及其与相关概念的联系。
- **本章要点** 用 3 到 5 条列出学习目标。
- **可运行的 SQL 示例** 用一个代码块完整演示这个概念，与 `source/` 中对应的脚本保持一致。
- **示例讲解** 用 1 到 3 段解释关键语句和这样写的原因。
- **运行方式** 给出 `psql -f source/lesson.sql postgres` 命令和预期输出示例。
- **常见误区** 列出实际使用中容易遇到的错误和出人意料的行为，分享解决问题的经验。
- **提示** 提供一条简短、实用且鲜为人知的建议。
- **动手练习** 给出一两个小改动，让读者亲自输入并观察结果。
- **页脚** 链接到示例脚本、下一章和目录。

请确认示例可以在 PostgreSQL 稳定版运行。本书默认以 PostgreSQL 17 为准。介绍近几个版本新增的功能时，注明支持它的最低版本。

### 示例脚本

每章链接到 `source/` 下对应的 `.sql` 文件。若主题名为保留字或常见标识符，文件名可加 `-example` 后缀，例如 `user-table-example.sql`。示例应简洁，聚焦本章主题。

### Markdown 格式

- 使用标准 Markdown。SQL 和终端代码块分别标记为 `sql` 和 `bash`。
- 使用相对链接。在 `chapters/` 内链接下一章可用 `(next-topic.md)`，链接源文件可用 `(../source/script.sql)`。
- 每一节的最后一章链接到下一节的第一章。全书最后一章用 `[返回目录](../README.md)` 链回目录。

### 运行示例

英文版命令从仓库根目录运行。验证中文版时，先进入 `zh-CN/`，再运行 `psql -f source/script.sql`。如需明确指定数据库，可用 `psql -f source/script.sql postgres`。

示例要求 PostgreSQL 服务正在运行，除非另有说明，默认使用 `postgres` 数据库。建议改用独立的练习库。可以设置 `PGDATABASE`，或直接把数据库名作为参数传给 `psql`。提交前请核对示例输出。

## 仓库结构

```text
postgres-by-example/
├── README.md          英文简介与目录
├── CONTRIBUTING.md    英文贡献指南
├── LICENSE            CC BY 4.0 许可证原文
├── book.yaml          英文书籍信息与章节顺序
├── chapters/          英文章节
├── source/            SQL 示例脚本
└── zh-CN/             简体中文版，沿用相同的章节和脚本文件名
```

## 许可

提交贡献即表示你同意自己的贡献与本项目采用相同的[知识共享署名 4.0 国际许可协议（CC BY 4.0）](https://creativecommons.org/licenses/by/4.0/)。

## 提问与建议

欢迎在 [GitHub](https://github.com/boringcollege/postgres-by-example/issues) 上提交议题。
