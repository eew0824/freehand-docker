# FreeHand

通过 Docker Compose 运行 FreeHand CLI，默认使用 DeepSeek API。

## 预装环境

- Python 3.12、pip、Node.js LTS、npm、npx
- Playwright（Node.js）、Chromium 及浏览器运行依赖
- Bash、Git、curl、ripgrep、xz-utils、unzip
- ca-certificates、libatomic1、libstdc++6

## 首次使用

启动 Docker Desktop，在本目录打开 PowerShell，创建配置文件（保留已有配置）。

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

在 `.env` 中填写 `DEEPSEEK_API_KEY`，可选填 `DEEPSEEK_MODEL`（默认 `deepseek-flash`）。

构建镜像时会启动一次无头 Chromium，验证 Playwright 可用。

```powershell
docker compose build
```

临时脚本可直接用 `require('playwright')`。项目自带的 Playwright 若版本不同，可能需要另装匹配的浏览器。

## 常用命令

开启新会话

```powershell
docker compose run --rm freehand
```

继续最近一次会话

```powershell
docker compose run --rm freehand -c
```

选择历史会话

```powershell
docker compose run --rm freehand --resume
```

更新 FreeHand 并重建镜像

```powershell
docker compose build --pull --no-cache
```

## 工作区

`--rm` 在退出时删除容器，保留工作区和会话。按 [AGENTS.md](AGENTS.md) 的约定，最终成果导出到 [exports](./exports/) 下的项目目录。
