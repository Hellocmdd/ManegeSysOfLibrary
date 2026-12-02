# AI 生成结果归档

> 归档重要的 AI 原始输出与后续人工修改。记录中的口令、主机信息均已脱敏；最终事实以仓库代码与真库测试结果为准。

## 条目 AI-GEN-001

- 对应 Prompt 编号：AI-001
- 生成内容类型：测试数据与集成测试设计
- 原始输出摘要：建议按 10 读者 / 20 书籍 / 30 副本 / 15 借阅构造基线，并用集成测试校验当前逾期条数
- 人工发现问题：固定日期会随时间漂移——`BR003` 在 2026-11-25、`BR001` 在 2026-12-02 先后从“在借未到期”变成“当前逾期”，导致基线变成 3 条，与“当前逾期 2 条（BR004、BR009）”冲突
- 修改依据：当前逾期口径为 `return_date IS NULL AND due_date < CURDATE()`；借期固定 30 天；测试基线不应依赖某个具体日期
- 修改后结果：借阅日期统一改为相对 `CURDATE()` 生成——在借记录 10 天前借出 / 20 天后到期，当前逾期记录 60 天前借出 / 30 天前到期且未归还，曾逾期归还记录 70/40/35 天前
- 验证方式：Docker MySQL 8.4 与远程 MySQL 9.7.2 均执行 `06_测试数据.sql`，当前逾期稳定为 2，曾逾期为 4
- 最终状态：部分采纳（结构采纳，日期人工修正）

## 条目 AI-GEN-002

- 对应 Prompt 编号：AI-002
- 生成内容类型：存储过程与 JDBC 事务封装
- 原始输出摘要：借/还/续用事务保证一致性，Java 侧用 `CallableStatement` 调过程并复查结果
- 人工发现问题：真库集成测试中借书全部落入 `-4`；调试过程捕获到 `Illegal mix of collations (utf8mb4_unicode_ci,IMPLICIT) and (utf8mb4_general_ci,IMPLICIT)`
- 修改依据：过程入参与局部字符串变量需与表列排序规则一致；CHECK 中的中文字面量也需显式排序规则
- 修改后结果：过程入参与局部 `VARCHAR` 显式 `COLLATE utf8mb4_unicode_ci`；`Borrow.status` 列与 CHECK 字面量显式排序规则；JDBC URL 增加 `connectionCollation=utf8mb4_unicode_ci`
- 验证方式：`RUN_DB_INTEGRATION=1 mvn test`，25/25 通过（含 7 个真库集成用例）
- 最终状态：部分采纳（分层采纳，排序规则人工补强）

## 条目 AI-GEN-003

- 对应 Prompt 编号：AI-003
- 生成内容类型：Docker Compose 本地数据库初始化
- 原始输出摘要：给出 `mysql:8.4` 容器、3307 端口与初始化脚本挂载方案
- 人工发现问题：首次初始化报 `Data truncated for column 'role' at row 1`；Docker entrypoint 对每个 SQL 文件单独建连接，未继承客户端字符集
- 修改依据：含中文枚举与测试数据的 SQL 文件必须自带 `SET NAMES utf8mb4;`
- 修改后结果：在 `05_存储过程.sql`、`06_测试数据.sql` 及 Java 配套副本开头补 `SET NAMES utf8mb4;`；Compose 密码改为 `.env` 插值
- 验证方式：`docker compose down -v && docker compose up -d --wait` 后基线为借阅 15 / 当前逾期 2，Java 与前端真库测试均通过
- 最终状态：部分采纳（容器方案采纳，字符集与密码外置人工补强）
