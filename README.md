# ![FreeHand Docker](docs/banner.svg)

![Docker Compose](https://img.shields.io/badge/Docker-Compose-2463ad?style=flat-square)
![Python 3.12](https://img.shields.io/badge/Python-3.12-356698?style=flat-square)
![Node.js LTS](https://img.shields.io/badge/Node.js-LTS-33734b?style=flat-square)
![Playwright Headless Shell](https://img.shields.io/badge/Playwright-Headless%20Shell-14756b?style=flat-square)

用 Docker Compose 运行 [Microsoft FreeHand](https://github.com/microsoft/FreeHand)，默认接入 DeepSeek API。

> 本项目是 Microsoft FreeHand 的第三方 Docker 运行环境，与 Microsoft 无官方关联。
>
> 容器可访问网络、API Key 和挂载的导出目录，请勿提供不必要的敏感信息。

## 快速开始

启动 Docker Desktop，在项目目录用 PowerShell 创建配置文件。

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

在 `.env` 中填写 `DEEPSEEK_API_KEY`。`DEEPSEEK_MODEL` 默认为 `deepseek-flash`。

首次使用或升级时，构建一次共用镜像。

```powershell
docker compose build
```

## CLI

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

## Web

前台启动，按 `Ctrl+C` 停止。

```powershell
docker compose up web
```

在本机浏览器打开终端输出的**完整链接** `http://127.0.0.1:8787/?token=…`。重启后请使用新链接，切勿分享令牌或日志。

首次启动时，Web 使用 `.env` 初始化 DeepSeek，已有模型设置优先。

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

停止 Web 服务

```powershell
docker compose stop web
```

</details>

## 多项目

用 `-p` 指定项目名。每个项目独享工作区、会话和导出目录，共用镜像和 API Key。不加 `-p` 时默认使用当前目录名。

创建或打开项目

```powershell
docker compose -p snake-game run --rm freehand
```

继续该项目的最近会话

```powershell
docker compose -p snake-game run --rm freehand -c
```

用 Web 打开同一项目

```powershell
docker compose -p snake-game up web
```

并行运行另一个 Web 时，在新的 PowerShell 窗口指定空闲端口（默认 `8787`，内部转发保留 `8788`）。

```powershell
$env:WEB_PORT = "8790"
```

```powershell
docker compose -p todo-app up web
```

查看日志或停止服务时也要带上相同的 `-p 项目名`。

## 镜像管理

更新 FreeHand

```powershell
docker compose build --pull --no-cache
```

<details>
<summary>可选 · 更换 Debian 镜像源</summary>

默认使用官方 HTTPS 源。下载较慢时，可改用[清华镜像源](https://mirrors.tuna.tsinghua.edu.cn/help/debian/)。

```powershell
docker compose build --build-arg DEBIAN_MIRROR=https://mirrors.tuna.tsinghua.edu.cn
```

自定义镜像站需同时提供 `/debian` 和 `/debian-security`。

</details>

## 工作区与导出

![终端和本机浏览器分别连接 CLI 与 Web 容器，共用 DeepSeek API、工作区、会话和导出目录](docs/architecture.svg)

同一项目的 CLI 和 Web 共享工作区和会话，避免同时操作同一会话。按 [AGENTS.md](AGENTS.md) 约定，容器内的 `/exports/` 对应宿主机的 `./exports/<项目名>/`。

从旧版升级时，先退出旧容器，再重新启动。沿用原项目名可继续使用原数据卷。旧导出文件留在原处，选择新项目名时请避开已有的导出目录。

## 预装环境

- Python 3.12、pip、Node.js LTS、npm、npx
- Playwright（Node.js）、Chromium Headless Shell 及运行依赖
- Bash、Git、curl、ripgrep、xz-utils、unzip
