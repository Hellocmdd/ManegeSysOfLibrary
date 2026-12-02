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

## 条目 AI-GEN-004

- 对应 Prompt 编号：AI-004
- 生成内容类型：SQL（统计报表）
- 原始输出摘要：逾期清单直接用 `WHERE br.is_overdue = 1 ORDER BY br.due_date`，未区分"曾逾期"与"当前逾期"
- 人工发现问题：`Borrow.is_overdue` 是"这条借阅发生过逾期"的标记，还书时按当时是否超期写入、并不会清零；用它筛"当前逾期"会把已归还但当时超期的记录也算进来（测试数据里 `BR005`、`BR015` 就是这种历史逾期，报表会多出 2 条）
- 修改依据：A-3 范式中该冗余字段的维护规则写在 `05_存储过程.sql` 的 `return_book` 与 `renew_book` 里——只有"未归还且过了应还日期"才叫当前逾期，等价条件应直接读 `return_date` 与 `due_date`，不依赖冗余标记
- 修改后结果：改为 `WHERE br.return_date IS NULL AND br.due_date < CURDATE()`，同时输出 `DATEDIFF(CURDATE(), br.due_date) AS overdue_days`；并在 `docs/08_前端交付物/README.md` 写明"不要用 `is_overdue = 1`"及原因
- 验证方式：真库基线核对——当前未归还 8 条、当前逾期 2 条（`BR004`、`BR009`），报表数字与功能测试报告的 IT-001 一致；`src/frontend/sql/09_查询样例.sql` 保留两种写法的对照
- 最终状态：部分采纳（结构采纳，口径纠正）

## 条目 AI-GEN-005

- 对应 Prompt 编号：AI-005
- 生成内容类型：Python（存储过程调用）
- 原始输出摘要：
  ```python
  cursor.execute("CALL borrow_book(%s, %s)", (reader_id, copy_id))
  # 没有异常就提示"借书成功"
  ```
- 人工发现问题：后端权威签名是 `borrow_book(IN p_reader_id, IN p_copy_id, OUT p_result)`，**三个参数**。两参调用在 MySQL 端直接报参数个数不匹配；即使调用成功也拿不到 `0/-1/-2/-3/-4` 的返回码，页面无法区分"副本不在馆"和"读者已借满"。同类问题还出现在 `return_book` / `renew_book`：过程对不存在的记录只静默更新 0 行，不抛异常，代码却把"没异常"当成成功
- 修改依据：`05_存储过程.sql` 的过程定义与 `src/frontend/tests/test_contract.py` 对过程签名的断言；存储过程内部已经开事务并 `ROLLBACK`，前端只需忠实翻译返回码
- 修改后结果：`db.call_borrow_book()` 执行 `CALL borrow_book(%s, %s, @p_result)` → `_drain()` 消费空结果集 → `SELECT @p_result AS result`；`call_return_book()` 复查 `status == "已归还" and return_date is not None`；`call_renew_book()` 先取 `due_date`、调用后再比较，且要求 `status == "在借"`
- 验证方式：Java 侧真库集成 `IT-002/-003/-004/-005/-006/-007` 覆盖借书成功与 -1/-2/-3、还书幂等、续借；前端桩测试覆盖 -3 与"续借失败"两条页面路径，均按预期渲染提示
- 最终状态：弃用原始输出，改用三参 + 返回码映射

## 条目 AI-GEN-006

- 对应 Prompt 编号：AI-006
- 生成内容类型：批处理脚本（Windows 一键启动）
- 原始输出摘要：带中文注释的 `start.bat`，例如
  ```bat
  rem 创建虚拟环境
  echo 正在创建虚拟环境...
  if errorlevel 1 (echo 创建失败，请检查 Python 是否安装 && pause && exit /b 1)
  ```
- 人工发现问题：cmd 按**当前控制台代码页**（简体中文系统为 GBK/936）解码批处理文件，UTF-8 中文会破坏行结构，实测报 `'v' is not recognized as an internal or external command`、`The syntax of the command is incorrect.`；`if (...)` 里再套带括号的 `echo` 文案也会提前闭合括号
- 修改依据：批处理文件本身只做"机械动作"，没有必要放中文；提示信息用英文即可，中文说明放在 README 里
- 修改后结果：整个脚本改为纯 ASCII（注释与提示全英文）、用 `goto :label` 分段、失败分支统一 `pause` + `exit /b 1`，并补 venv 缺 pip 时的 `ensurepip` 兜底
- 验证方式：生成 CRLF、无 BOM 的测试副本（`app.py` 换成 `-c "print('launch ok')"`、`pause` 换成 `rem`），在 cmd 下跑通 `[1/4] → [4/4]`，退出码 0；另一条路径（缺 venv、缺依赖）也各跑一次
- 最终状态：部分采纳（流程采纳，文案与结构重写）

## 条目 AI-GEN-007

- 对应 Prompt 编号：AI-007
- 生成内容类型：依赖清单 / 排障建议
- 原始输出摘要：`requirements.txt` 带中文注释；排障回答判断为"版本约束过严"，建议放宽 `Flask>=3.0,<4.0` 并换清华源
- 人工发现问题：两个判断都不对。① `requirements.txt` 里的中文让 pip 直接抛 `UnicodeDecodeError: 'gbk' codec can't decode byte 0xab in position 265`——Windows 上 pip 用系统 locale 解码该文件；② 报错 `SSLEOFError(8, 'EOF occurred in violation of protocol (_ssl.c:997)')` 与版本无关：`pypi.org` 与镜像域名被解析到 `198.18.0.x`（代理 fake-ip 段），系统代理 `127.0.0.1:7890` 接管，而 venv 内 pip 22.2.1 的 TLS 栈与该代理握手即被切断。对照实验：同一 Python 的 `urllib` 能完整下载索引页，全局 pip 26.1.2 走 HTTPS 也正常
- 修改依据：先隔离变量（同一网络下换工具成功），再定位到"旧 pip + 代理 + TLS"，而不是改版本约束去掩盖问题
- 修改后结果：`requirements.txt` 改纯 ASCII 注释、版本范围保持 `Flask>=3.0,<4.0` / `PyMySQL>=1.1,<2.0`；`start.bat` 增加四级镜像回退，最后一级是阿里云纯 HTTP + `--trusted-host`
- 验证方式：在 pip 22.2.1 的临时 venv 里前三级失败、第四级成功装上 Flask 3.1.3 + PyMySQL 1.2.4；用户随后关掉全局代理，HTTPS 路径也恢复正常
- 最终状态：部分采纳（回退策略与 ASCII 约束采纳，版本判断弃用）

## 条目 AI-GEN-008

- 对应 Prompt 编号：AI-004、AI-008
- 生成内容类型：Python 工程结构 / 规范文档
- 原始输出摘要：一个约 600 行的 `app.py` 包含路由、SQL、连接与配置；`config.py` 示例里 `'password': '123456'`；规范文档把成员姓名与固定分工写进条文，并把 `CALL borrow_book(reader_id, copy_id)` 两参写法当作正确示例
- 人工发现问题：与 `.agent/conventions/code-style.md`（单文件 ≤400 行、只改前端目录、依赖最小化）冲突；密码入库违反 N4 硬约束；规范里写死姓名违反"规范不随人员变动失效"的原则；两参过程调用与后端权威脚本不符，会让后续所有调用方跟着错
- 修改依据：以 `src/backend/sql/05_存储过程.sql` 与 `.agent/AGENT.md` 的硬约束为准，规范中只描述模块归属（前端线 / 实现线 / 设计线），不写人名
- 修改后结果：拆为 `config.py` / `db.py` / `queries.py` / `app.py` 四层，密码只从环境变量读取；规范改为"以 `src/backend/sql/` 为唯一权威"，过程签名统一标注 OUT 参数
- 验证方式：`pytest -m "not integration"` 13 passed；样式自检（docstring `*Args:`/`*Return:`、显式参数与返回类型、≤100 列）全部通过；`grep` 确认规范中无姓名/学号残留，PR #2 合并
- 最终状态：部分采纳
