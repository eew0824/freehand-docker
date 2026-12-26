# ![FreeHand Docker](docs/banner.svg)

![Docker Compose](https://img.shields.io/badge/Docker-Compose-2463ad?style=flat-square)
![Python 3.12](https://img.shields.io/badge/Python-3.12-356698?style=flat-square)
![Node.js LTS](https://img.shields.io/badge/Node.js-LTS-33734b?style=flat-square)
![Playwright Headless Shell](https://img.shields.io/badge/Playwright-Headless%20Shell-14756b?style=flat-square)

用 Docker Compose 运行 [Microsoft FreeHand](https://github.com/microsoft/FreeHand)，支持 Web UI 和 CLI，默认接入 DeepSeek API。

[快速开始](#quick-start) · [Web UI](#web) · [CLI](#cli) · [多项目](#workspaces) · [环境与更新](#environment)

![同一项目的 CLI 与 Web 容器共用工作区、会话和导出目录](docs/architecture.svg)

<a name="quick-start"></a>

## ![Quick Start](docs/sections/quick-start.svg)

启动 Docker Desktop，在仓库目录用 PowerShell 创建配置文件。

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

在 `.env` 中填写 `DEEPSEEK_API_KEY`，然后构建共用镜像。`DEEPSEEK_MODEL` 默认为 `deepseek-flash`。

```powershell
docker compose build
```

<a name="web"></a>

## ![Web UI](docs/sections/web.svg)

前台启动，按 `Ctrl+C` 停止。

```powershell
docker compose up web
```

在本机浏览器打开终端输出的**完整链接**（含 `?token=…`）。重启后请使用新链接，切勿分享令牌或日志。

首次启动从 `.env` 初始化 DeepSeek，已有模型设置优先。

<details>
<summary>后台运行</summary>

后台启动

```powershell
docker compose up -d web
```

查看最新访问链接

```powershell
docker compose logs web | Select-String 'token=' | Select-Object -Last 1
```

停止服务

```powershell
docker compose stop web
```

</details>

<a name="cli"></a>

## ![CLI](docs/sections/cli.svg)

开启新会话

```powershell
docker compose run --rm freehand
```

继续最近会话

```powershell
docker compose run --rm freehand -c
```

选择历史会话

```powershell
docker compose run --rm freehand --resume
```

<a name="workspaces"></a>

## ![Workspaces](docs/sections/workspaces.svg)

各项目共用镜像和 API Key，源码、会话和导出目录彼此独立。

![一个镜像运行三个独立项目，各自导出到 exports 下的同名目录](docs/workspaces.svg)

用 Web 打开项目。`-p` 后填**自定义项目名**，这里以 `demo` 为例。省略 `-p` 时默认使用仓库目录名。

```powershell
docker compose -p demo up web
```

按 [AGENTS.md](AGENTS.md) 约定，成果写入 `/exports/`，在本机的 `./exports/demo/` 查看。

查看日志或停止服务时也要带上 `-p demo`。

<details>
<summary>用 CLI 打开同一项目</summary>

开启新会话

```powershell
docker compose -p demo run --rm freehand
```

继续最近会话

```powershell
docker compose -p demo run --rm freehand -c
```

同一项目的 Web 和 CLI 共享工作区和会话，避免同时操作同一会话。

</details>

<details>
<summary>并行启动多个 Web 项目</summary>

在另一个 PowerShell 窗口指定空闲端口。默认端口为 `8787`，`8788` 留给内部转发。

```powershell
$env:WEB_PORT = "8790"
```

启动另一个项目 `demo-2`

```powershell
docker compose -p demo-2 up web
```

</details>

<details>
<summary>数据持久化与旧版迁移</summary>

`/work` 保存源码和依赖，`/freehand-home` 保存会话和配置。退出容器后，使用相同项目名即可复用两个数据卷。

升级前先退出旧容器，构建后重新启动。旧导出文件留在原处，新项目名请避开已有导出目录。

</details>

<a name="environment"></a>

## ![Environment](docs/sections/environment.svg)

![Python、Node.js、Playwright、Git 和 Bash](docs/environment.svg)

预装 Python 3.12（pip）、Node.js LTS（npm、npx）、Playwright（Chromium Headless Shell）、Git、Bash、curl、ripgrep、xz-utils 和 unzip。

<details>
<summary>更新 FreeHand</summary>

拉取基础镜像并重新构建

```powershell
docker compose build --pull --no-cache
```

</details>

<details>
<summary>更换 Debian 镜像源</summary>

默认使用官方 HTTPS 源，下载较慢时可改用[清华镜像源](https://mirrors.tuna.tsinghua.edu.cn/help/debian/)。

```powershell
docker compose build --build-arg DEBIAN_MIRROR=https://mirrors.tuna.tsinghua.edu.cn
```

自定义镜像站需同时提供 `/debian` 和 `/debian-security`。

</details>

---

> 本项目是 Microsoft FreeHand 的第三方 Docker 运行环境，与 Microsoft 无官方关联。
>
> 容器可访问网络、API Key 和挂载的导出目录，请勿提供不必要的敏感信息。
