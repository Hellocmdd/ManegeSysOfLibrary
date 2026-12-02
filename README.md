# 图书管理系统 · 数据库大作业

> **小组**：张展博（建模）· 谭博友（后端）· 段绪礼（前端）
> **数据库**：MySQL 9.7.2（远程实例；任务书要求 8.4 LTS，差异见 [环境说明](docs/环境说明.md)）· InnoDB · utf8mb4
> **代码托管**：GitHub（`git@github.com:Hellocmdd/ManegeSysOfLibrary.git`）
> **截止**：2026-12-04

图书管理系统数据库设计与实现。项目按「数据库设计 → 后端实现 → 前端应用」三条主线推进，最终交付数据库脚本、应用源码、截图、查询样例与小组报告。

## 小组成员与分工

| 成员   | 角色        | 主线         | 核心职责                                                             |
| ------ | ----------- | ------------ | -------------------------------------------------------------------- |
| 张展博 | 建模 & 文档 | 数据库设计线 | 概念建模（ER 图）→ 逻辑设计（关系模式）→ 物理设计（数据字典）      |
| 谭博友 | 后端 & SQL  | 实现线       | MySQL 建库建表 → 借还续存储过程 → 示例数据 → Java/JDBC 命令行程序 |
| 段绪礼 | 前端 & 报表 | 应用线       | Flask 页面 + 各类查询/统计/报表                                      |

详细任务、排期与依赖见 [docs/00_分工与进度.md](docs/00_分工与进度.md)。该文件是唯一有效的分工与进度登记文档；如有差异，以它与课程任务书为准并向组内报告。

## 技术选型

- **数据库**：MySQL 9.7.2（远程实例），存储引擎 InnoDB，字符集 utf8mb4
- **后端**：Java 21 + JDBC（MySQL Connector/J），命令行程序，采用 `util/dao/service/Main` 分层；按课程任务书实现，不引入 Web 框架
- **前端**：`src/frontend/` 的 Flask + Jinja2 + 原生 CSS，Python 3.10+，驱动为 PyMySQL（不用 ORM）；远程库经 Tailscale 访问，连接参数只放在本地 `.env`
- **设计工具**：draw.io（ER 图）、Excel（数据字典）
- **工程规范**：[.agent/README.md](.agent/README.md) 与 [.agent/java-jdbc/README.md](.agent/java-jdbc/README.md)

## 目录结构

```text
ManegeSysOfLibrary/
├── .agent/                    ← AI 协作提示词与 Java/JDBC 规范
├── .env.example               ← 前后端共用的唯一环境变量模板
├── .github/workflows/ci.yml   ← CI：Java / 前端 / 契约 / Docker 真库集成
├── docker-compose.yml         ← 本地 MySQL 8.4 容器
├── start.sh / start.bat       ← 一键启动（--content=all|backend|frontend|database）
├── pom.xml                    ← Maven 依赖与构建配置
├── src/
│   ├── backend/
│   │   ├── main/java/com/library/   ← Java/JDBC 源码
│   │   ├── test/java/               ← Java 测试
│   │   └── sql/                     ← 后端线 SQL 与 Java 配套脚本
│   └── frontend/                ← Flask + Jinja2 前端运行时代码
│       ├── app.py / config.py / db.py / queries.py
│       ├── requirements.txt
│       ├── start.bat / start.sh
│       └── templates/ / static/
├── docs/                      ← 设计线成果与交付模板
│   ├── 00_分工与进度.md
│   ├── 环境说明.md
│   ├── 01_项目需求分析/
│   │   └── 需求分析报告.md   ← 数据库设计的前置依据
│   ├── 02_数据库概念设计/
│   │   ├── 01_ER图.mmd
│   │   └── ER图/
│   ├── 03_数据库逻辑设计/
│   │   ├── 02_关系模式.md
│   │   ├── 03.1_范式检查说明.md
│   │   ├── 03_数据字典.xlsx
│   │   └── tools/gen_datadict.py
│   ├── 05_JDBC应用编程/
│   ├── 06_测试与优化/
│   ├── 07_AI辅助过程/
│   └── 08_前端交付物/
│       ├── README.md
│       ├── 08_前端页面截图/
│       └── 09_查询样例.sql
├── README.md                  ← 本文件
└── LICENSE                    ← Apache License 2.0
```

> 设计线成果与前端交付文档在 `docs/`，后端线 SQL 与 Java 工程在 `src/backend/`，前端运行时代码在 `src/frontend/`；三者技术选型与既有实现保持不变。

## 快速开始

### 一键启动

根目录启动脚本支持 `--content` 参数：

| 参数                            | 行为                                                       |
| ------------------------------- | ---------------------------------------------------------- |
| 无参数 / `--content=frontend` | 仅启动 Flask 前端（默认，输出直接可见）                    |
| `--content=all`               | 启动 Docker 数据库 → JDBC 连接检查 → 前台启动 Flask 前端 |
| `--content=backend`           | 启动 Docker 数据库 → 前台启动 Java CLI                    |
| `--content=database`          | 仅启动 Docker MySQL                                        |

使用方式：

```bash
# Linux / macOS / WSL
./start.sh --content=all
./start.sh --content=backend
./start.sh --content=frontend
./start.sh --content=database
```

```bat
rem Windows
start.bat --content=all
start.bat --content=backend
start.bat --content=frontend
start.bat --content=database
```

> Windows 的 cmd 会把批处理参数按 `=`、`,`、`;` 再切一次，`--content=all` 实际以 `--content`、`all` 两个参数传进脚本，旧版脚本因此报 `Unknown argument: --content`。现在三种写法都支持：`start.bat --content=all`、`start.bat --content all`、`start.bat all`（`start.sh` 不受影响）。

`all`、`backend`、`database` 需要本机已安装 Docker，并且 `.env` 中的 `DB_*` 指向 Docker 容器；`frontend` 不依赖 Docker。Java CLI 只在 `backend` 模式下交互启动。

### 本地 Docker 数据库（可选）

仓库根目录提供 `docker-compose.yml`，用 MySQL 8.4 容器替代远程库，便于离线答辩和重复重置测试数据。

1. 复制 `.env.example` 为 `.env`，把数据库配置改为本地容器：
   ```ini
   DB_HOST=127.0.0.1
   DB_PORT=3307
   DB_NAME=storageoflibrarysys
   DB_USER=library
   DB_PASSWORD=<本地 library 用户口令>
   MYSQL_ROOT_PASSWORD=<本地 root 口令>
   ```
2. 启动容器：
   ```bash
   docker compose up -d
   docker compose ps
   ```
3. 首次启动时会自动按 `04_init.sql → 05_存储过程.sql → 06_测试数据.sql` 初始化；之后可直接运行前端和集成测试。
4. 需要重新初始化（会清空容器数据卷）：
   ```bash
   docker compose down -v
   docker compose up -d
   ```

该方案已在 MySQL 8.4.13 上验证：干净初始化后基线为借阅 15 / 当前逾期 2，Java 测试 25/25 通过（含 7 个真库集成用例），前端真库冒烟通过。

远端 MySQL 9.7.2 仍可继续使用；切换方式就是修改 `.env` 里的 `DB_HOST` / `DB_PORT` / `DB_USER` / `DB_PASSWORD`。

### 后端（Java/JDBC）

1. 复制根目录 `.env.example` 为根目录 `.env`，填写数据库与 Flask 配置；密码只写本地 `.env`，不要提交。
2. 导入数据库脚本：按 `src/backend/sql/04_init.sql` → `05_存储过程.sql` → `06_测试数据.sql` 顺序执行；`src/backend/sql/java/` 下三份脚本是与权威脚本同口径的配套副本。当前远程库已授予 `REFERENCES`，三步脚本已实际执行通过。
3. 测试 JDBC 连接：

```bash
mvn -q exec:java -Dexec.mainClass=com.library.util.ConnectionCheck
```

4. 运行测试或命令行程序：

```bash
mvn test
mvn -q exec:java -Dexec.mainClass=com.library.Main
```

首次运行会下载 Maven 依赖。具体版本与连接信息见 [环境说明](docs/环境说明.md)。

### 前端（Flask）

```bash
cd src/frontend
py -3.10 -m venv .venv                                    # Windows；Linux/macOS 用 python3 -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt   # Linux/macOS: .venv/bin/pip install -r requirements.txt
.venv\Scripts\python app.py                               # 浏览器访问 http://127.0.0.1:5000
```

也可以直接双击 `src/frontend/start.bat`（Windows）或在 `src/frontend/` 执行 `./start.sh`：脚本会建 venv、按镜像顺序装依赖、缺 `.env` 时从根目录模板复制、自检数据库连通性后再启动。

连接参数统一写在**仓库根目录 `.env`**（模板 `.env.example`），优先级：系统环境变量 > `src/frontend/.env` > 根目录 `.env` > 代码默认值。远程库在 Tailscale 内网，接入步骤与错误对照见 [docs/08_前端交付物/README.md](docs/08_前端交付物/README.md) 第 4 节；没有 Tailscale 时用本地 Docker 库（见上一节，实测 `DB_PORT=3308`、`DB_SSL=0`）。

## 测试

```bash
# Java 后端
mvn test

# 前端与前后端契约（不需要远程数据库）
src/frontend/.venv/bin/python -m pytest -q -m "not integration"

# 真实数据库冒烟（需能连上远程 MySQL）
RUN_DB_INTEGRATION=1 src/frontend/.venv/bin/python -m pytest -q -m integration

# Java 真库集成测试（同样由 RUN_DB_INTEGRATION 门控，默认跳过）
RUN_DB_INTEGRATION=1 mvn test
```

CI 配置在 `.github/workflows/ci.yml`，包含 Java 构建测试、前端测试、前后端契约和 Docker MySQL 真库集成四类作业。真库集成在 Ubuntu 上用临时容器执行，不连接远程库，也不需要向 CI 配置真实数据库密码。

Windows 下把 `src/frontend/.venv/bin/python` 换成 `src/frontend\.venv\Scripts\python.exe`；`mvn` 使用 `JAVA_HOME`，指向 JDK 17 会报"不支持发行版本 21"（见 [环境说明](docs/环境说明.md) 4.4 节）。

## 文档索引

| 文档                                                                                                                                                                                                           | 内容                                                          |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------- |
| [需求分析报告](docs/01_项目需求分析/需求分析报告.md)                                                                                                                                                            | 角色、业务流程、功能清单与验收口径                            |
| [ER 图](docs/02_数据库概念设计/01_ER图.mmd) · [关系模式](docs/03_数据库逻辑设计/02_关系模式.md) · [范式检查](docs/03_数据库逻辑设计/03.1_范式检查说明.md) · [数据字典](docs/03_数据库逻辑设计/03_数据字典.xlsx) | 数据库设计线成果                                              |
| [数据库设计总述](docs/数据库设计总述.md)                                                                                                                                                                        | 从需求到物理实现的整体说明                                    |
| [JDBC 应用编程](docs/05_JDBC应用编程/README.md)                                                                                                                                                                 | 分层结构、三个存储过程的调用方式与参数绑定                    |
| [功能测试报告](docs/06_测试与优化/功能测试报告.md)                                                                                                                                                              | Java 25 个用例（含 7 个真库集成）、前端 13 项测试与页面自检   |
| [环境说明](docs/环境说明.md)                                                                                                                                                                                    | 版本清单、远程 Tailscale 与本地 Docker 两套环境、Windows 侧坑 |
| [Prompt 记录](docs/07_AI辅助过程/Prompt记录.md) · [AI 生成结果](docs/07_AI辅助过程/AI生成结果.md) · [效果评价](docs/07_AI辅助过程/AI辅助效果评价.md)                                                            | AI 辅助过程归档与纠错案例                                     |
| [前端交付物说明](docs/08_前端交付物/README.md)                                                                                                                                                                  | 页面清单、启动方式、数据库连接与已知限制                      |
| [分工与进度](docs/00_分工与进度.md)                                                                                                                                                                             | 成员分工、交付节点与进度                                      |

## 许可

本项目采用 [Apache License 2.0](LICENSE)。
