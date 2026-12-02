# Prompt 记录

> 保留重要 Prompt 与回答摘要，账号、密码、主机信息均已脱敏；记录可对应到 `AI生成结果.md` 与 `功能测试报告.md`。

## 记录编号：AI-001

- 日期：2026-11-25
- 任务环节：测试数据基线与真库集成测试
- 对应交付物：`src/backend/sql/06_测试数据.sql`、`DatabaseIntegrationTest`
- Prompt（脱敏）：集成测试期望当前逾期 2 条，实际得到 3 条。请依据“未归还且已过应还日期”的口径检查测试数据中哪条借阅记录不符合基线，并给出最小修改。
- 模型回答摘要：逐条比较 `return_date` 与 `due_date`，指出 `BR003` 的应还日期早于当前日期但仍未归还，建议调整 `borrow_date` / `due_date` 并保持 30 天借期。
- 人工检查发现的问题：固定日期方案只能修好当天；12/02 时 `BR001` 又会过期，因此必须把基线改成相对日期生成。
- 修改内容：借阅日期统一改用 `DATE_SUB/CURDATE()` 与 `DATE_ADD/CURDATE()`；在借 10 天前借出 / 20 天后到期，当前逾期 60 天前借出 / 30 天前到期，曾逾期归还 70/40/35 天前。
- 验证方式与结果：远程 9.7.2 与 Docker 8.4 上重跑脚本，当前逾期稳定为 2，集成测试 IT-001 通过。
- 结论：部分采纳

## 记录编号：AI-002

- 日期：2026-11-25
- 任务环节：存储过程真库调试
- 对应交付物：`src/backend/sql/05_存储过程.sql`、`DBUtil.java`
- Prompt（脱敏）：借书过程在 Java 集成测试中返回 -4，但直接执行各条 SQL 成功。请分析可能原因并给出不删外键、不改业务口径的修复方案。
- 模型回答摘要：建议检查字符集和排序规则，过程入参、局部变量、CHECK 字面量与 JDBC 连接都可能隐式使用不同 collation。
- 人工检查发现的问题：需先用 `GET DIAGNOSTICS` 捕获真实异常，不能凭猜测修改；直接改表排序规则会破坏既有权威口径。
- 修改内容：过程入参与局部字符串变量显式 `COLLATE utf8mb4_unicode_ci`，CHECK 字面量显式排序规则，JDBC URL 加 `connectionCollation`。
- 验证方式与结果：`RUN_DB_INTEGRATION=1 mvn test`，25/25 通过，借满 5 本回滚与还书幂等均通过。
- 结论：部分采纳

## 记录编号：AI-003

- 日期：2026-12-02
- 任务环节：Docker 本地数据库与 CI
- 对应交付物：`docker-compose.yml`、SQL 初始化脚本、`.github/workflows/ci.yml`
- Prompt（脱敏）：请根据现有六表脚本给出 MySQL 8.4 的 Compose 方案，要求首次启动自动初始化、密码不入库、避免 3306 端口冲突。
- 模型回答摘要：给出 `mysql:8.4`、3307 映射、命名数据卷、初始化脚本挂载与 healthcheck 草案。
- 人工检查发现的问题：草案路径与库名错误、密码硬编码；首次启动还因中文枚举报 `Data truncated for column 'role'`，说明初始化脚本需自带字符集设置。
- 修改内容：路径改为实际 `src/backend/sql/`，库名改为 `storageoflibrarysys`，密码改 `.env` 插值，SQL 文件补 `SET NAMES utf8mb4`，CI 新增 Ubuntu Docker 真库集成作业。
- 验证方式与结果：清空数据卷后 Compose 初始化成功；Java 25/25、前端真库冒烟 1 passed；CI 配置静态校验通过。
- 结论：部分采纳
