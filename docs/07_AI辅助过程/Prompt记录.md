# Prompt 记录

> 保留重要 Prompt 与回答摘要，账号、密码、主机信息均已脱敏；记录可对应到 `AI生成结果.md` 与 `功能测试报告.md`。
>
> AI-001 ~ AI-003 来自设计线与实现线（数据库脚本、存储过程、Docker 与 CI），AI-004 ~ AI-009 来自前端线（Flask 页面、过程调用、一键启动、`.agent` 规范、Tailscale 适配）。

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

## 记录编号：AI-004

- 日期：2026-11-25
- 任务环节：前端技术方案与骨架搭建
- 对应交付物：`src/frontend/{app.py, config.py, db.py, queries.py}`、`templates/`、`static/style.css`
- Prompt（脱敏）：用 Flask + Jinja2 实现图书管理系统的前端：登录、书目列表（可按书名/作者/分类筛选、分页）、借书/还书/续借、读者借阅历史、四张统计报表。不引入 ORM，直接写参数化 SQL。
- 模型回答摘要：给出 `login / books / borrow / return / renew / readers/<id> / reports` 七个路由的完整代码，SQL 用 `%s` 占位，`borrow_book` 用 `CALL ... @p_result` + `SELECT @p_result` 取返回值，报表四张查询一次写全。
- 人工检查发现的问题：
  1. 初版把全部代码塞进一个 `app.py`，约 600 行，与 `.agent/conventions/code-style.md` 的"单文件超 400 行要拆"冲突；
  2. `config.py` 示例里出现 `'password': '123456'` 这种硬编码；
  3. 部分报表查询没有 `ORDER BY`，同一数据两次执行顺序可能不同。
- 修改内容：拆成 `config.py`（连接参数与常量）/ `db.py`（连接生命周期、参数化查询、过程调用）/ `queries.py`（页面与报表 SQL）/ `app.py`（路由与登录态）；密码改为 `os.getenv("DB_PASSWORD", "")`；四张报表补齐 `ORDER BY`（热门榜并列时追加 `book_id`）。
- 验证方式与结果：`pytest -m "not integration"` 13 passed；`python -m compileall` 无语法错误；用桩驱动注入假数据后手工点通七个页面。
- 结论：采纳（结构经人工重组）

## 记录编号：AI-005

- 日期：2026-11-25
- 任务环节：存储过程调用与返回码处理
- 对应交付物：`src/frontend/db.py` 的 `call_borrow_book` / `call_return_book` / `call_renew_book`
- Prompt（脱敏）：后端提供的 `borrow_book` 是 `(IN p_reader_id, IN p_copy_id, OUT p_result)`，返回 0/-1/-2/-3/-4，另外两个过程没有返回码。前端怎么调才能在页面上正确提示成功或失败？
- 模型回答摘要：说明 PyMySQL 需要用 `nextset()` 把过程产生的空结果集消费掉，再 `SELECT @p_result`；对没有返回码的过程，建议调用后回查 `Borrow` 表判断状态是否真的变了。
- 人工检查发现的问题：初版回答直接写 `cursor.execute("CALL borrow_book(%s, %s)")` 两参调用，与真实签名不符；对 `return_book` 直接把"没有抛异常"当成成功，而过程对不存在的记录只是静默更新 0 行。
- 修改内容：`call_borrow_book` 固定 `CALL borrow_book(%s, %s, @p_result)` → `_drain()` → `SELECT @p_result AS result`；`call_return_book` 复查 `status == "已归还" and return_date is not None`；`call_renew_book` 先取 `due_date`、调用后比较是否变化，并要求 `status == "在借"`。
- 验证方式与结果：真库集成 `IT-002 ~ IT-007` 覆盖借书成功、-1、-2、-3、还书幂等、续借；前端桩测试覆盖 -3 与"续借失败"两条页面路径。
- 结论：部分采纳（返回码映射采纳，两参调用弃用）

## 记录编号：AI-006

- 日期：2026-11-25
- 任务环节：一键启动脚本 `start.bat`
- 对应交付物：`src/frontend/start.bat`
- Prompt（脱敏）：网页启动想做个 .bat 一键启动，双击就建虚拟环境、装依赖、起服务，方便演示，也方便同学用。
- 模型回答摘要：给出带中文注释与 `echo` 文案的批处理：建 venv → `pip install -r requirements.txt` → `python app.py`，失败分支 `pause`。
- 人工检查发现的问题：中文批处理在 cmd 下直接报 `'v' is not recognized as an internal or external command` 与 `The syntax of the command is incorrect.`——cmd 按控制台代码页（GBK）解码批处理文件，UTF-8 中文会把行结构读坏；另外 `if (...)` 块里带括号的 `echo` 文案也会提前闭合括号。
- 修改内容：整个文件改为纯 ASCII（注释与提示都用英文）；流程改用 `goto :label` 分段而不是嵌套 `if (...)`；失败分支统一 `pause` + `exit /b 1`；补 venv 里缺 pip 时 `ensurepip` 的兜底。
- 验证方式与结果：把 `app.py` 换成 `-c "print('launch ok')"`、`pause` 换成 `rem` 生成副本端到端跑通，退出码 0；正式脚本由用户本机双击验证。
- 结论：部分采纳（逻辑采纳，文案与结构按 Windows 限制重写）

## 记录编号：AI-007

- 日期：2026-11-25
- 任务环节：依赖安装失败排障
- 对应交付物：`src/frontend/start.bat` 的镜像回退、`requirements.txt`
- Prompt（脱敏）：start.bat 装依赖时报 `SSLError(SSLEOFError(8, 'EOF occurred in violation of protocol (_ssl.c:997)'))`，接着 `ERROR: No matching distribution found for Flask<4.0,>=3.0`，是不是版本写错了？
- 模型回答摘要：先判断为"版本约束过严"，建议放宽到 `Flask>=2.0`，并建议换清华源重试。
- 人工检查发现的问题：放宽版本后依旧失败，说明不是版本问题。实测：`pypi.org` 与各镜像的域名都被解析到 `198.18.0.x`（代理的 fake-ip 段），系统代理 `127.0.0.1:7890` 正在接管；venv 内 pip 为 22.2.1（`ensurepip` 自带），其 TLS 栈与代理组合握手即被切断；而同一台机器的 Python `urllib` 能完整读到简单索引页，全局 pip 26.1.2 也正常。
- 修改内容：`requirements.txt` 保持原版本范围不动；`start.bat` 的安装步骤改为四级回退（清华 → 阿里 HTTPS → PyPI → 阿里云纯 HTTP + `--trusted-host`），并把 `requirements.txt` 改成纯 ASCII 注释（pip 在 Windows 按系统 locale 解码该文件，UTF-8 中文会抛 `UnicodeDecodeError: 'gbk' codec can't decode ...`）。
- 验证方式与结果：在临时 venv（pip 22.2.1）里前三级失败、第四级成功装上 Flask 3.1.3 + PyMySQL 1.2.4；用户随后确认根因是"挂了全局代理"，关掉后 HTTPS 也正常。
- 结论：部分采纳（版本判断错误，镜像回退与 ASCII 约束采纳）

## 记录编号：AI-008

- 日期：2026-11-25
- 任务环节：协作规范 `.agent/` 填充
- 对应交付物：`.agent/AGENT.md`、`.agent/conventions/*.md`、`.agent/{review,test-writer,docs-writer,release}.md`
- Prompt（脱敏）：参考另一个项目的 `.agent` 规范（LicenseLens），给本项目的 `.agent` 也填充一套：中文、结论先行、硬约束编号、按需加载。Python 的规范要显式写参数与返回类型，注释用 `*Args:` / `*Return:` 分段。
- 模型回答摘要：给出 `AGENT.md` + 14 个规范文件的结构，包括任务类型表、规范索引、N1–N14 硬约束、审查/测试/文档/发布四类提示词。
- 人工检查发现的问题：初版把"成员姓名 + 固定分工"写进规范，违反"规范不写死分工"的原则；`03_前端线/README.md` 里的 `CALL borrow_book(reader_id, copy_id)` 两参写法被原样收进规范，与后端真实签名冲突；docstring 风格写成 `"""` + `Args:`，与要求的 `*Args:` 不一致。
- 修改内容：姓名与分工改为按模块表述；所有存储过程签名以 `src/backend/sql/05_存储过程.sql` 为准并标注 OUT 参数；docstring 统一 `*Args:` / `*Return:`；补充"报表数字必须实跑、不虚构测试与 CI"等约束。
- 验证方式与结果：Markdown 内部引用与代码围栏自检通过；`grep` 确认无姓名/学号残留；提交后 PR #2 合并进 `main`。
- 结论：采纳

## 记录编号：AI-009

- 日期：2026-12-02
- 任务环节：远程数据库（Tailscale 内网）接入适配
- 对应交付物：`src/frontend/{config.py, db.py, start.bat}`、`.env.example`、`docs/08_前端交付物/README.md`
- Prompt（脱敏）：组长的数据库放在 Tailscale 内网（100.x 地址），要求 `mysql --ssl-mode=REQUIRED` 登录。Flask 这边要怎么改才能连上，并且保证借期、逾期判定用的日期是准的？
- 模型回答摘要：建议给 PyMySQL 传 `ssl={"check_hostname": False}` 强制 TLS，并在连接后 `SET time_zone = '+08:00'`；新增一个启动自检函数，连不上时给出可操作的中文提示。
- 人工检查发现的问题：PyMySQL 不传 `ssl` 时是 PREFERRED，服务器没强制会静默降级为明文，所以必须传真值字典才能等价 `--ssl-mode=REQUIRED`；另外"登录了 Tailscale 客户端"不等于"加入了组长的 tailnet"，最初的报错信息只写"连不上数据库"无法指导排查。
- 修改内容：`config.py` 增加 `DB_SSL` / `DB_TIME_ZONE` 两个开关；`db.py` 增加 `check_connection()`，并把 2003/2013 翻译成"检查 Tailscale 登录与 Clash 是否接管 100.64.0.0/10"；`start.bat` 增加 `[3/4] checking database connection`（失败只告警）；文档补 7 步接入流程与错误对照表。
- 验证方式与结果：`py -3.10` 导入配置输出远程 host 与 `ssl` 参数正确；`pytest -m "not integration"` 13 passed；真库连接仍报 2013，定位到本机未加入 tailnet 且 Clash TUN 接管该网段，已开 issue 跟踪。
- 结论：部分采纳（适配代码采纳，"是不是版本问题"式的误判纠正后重写）
