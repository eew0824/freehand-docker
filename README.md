# ![FreeHand Docker](docs/banner.svg)

![Docker Compose](https://img.shields.io/badge/Docker-Compose-2463ad?style=flat-square)
![Python 3.12](https://img.shields.io/badge/Python-3.12-356698?style=flat-square)
![Node.js LTS](https://img.shields.io/badge/Node.js-LTS-33734b?style=flat-square)
![Playwright Chromium](https://img.shields.io/badge/Playwright-Chromium-14756b?style=flat-square)

用 Docker Compose 运行 [Microsoft FreeHand](https://github.com/microsoft/FreeHand) 原生 CLI，默认接入 DeepSeek API。容器退出后，源码和会话仍保留在独立的数据卷中。

## 快速开始

启动 Docker Desktop，在本目录打开 PowerShell。首次使用时复制配置模板。

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

在 `.env` 中填写 `DEEPSEEK_API_KEY`，可选填 `DEEPSEEK_MODEL`（默认 `deepseek-flash`）。

构建镜像时默认使用 Debian 官方 HTTPS 源，并自动启动无头 Chromium 验证环境。

```powershell
docker compose build
```

如果下载较慢，可改用[清华镜像源](https://mirrors.tuna.tsinghua.edu.cn/help/debian/)。`DEBIAN_MIRROR` 填写同时提供 `/debian` 和 `/debian-security` 的镜像站根地址。

```powershell
docker compose build --build-arg DEBIAN_MIRROR=https://mirrors.tuna.tsinghua.edu.cn
```

开启新会话

```powershell
docker compose run --rm freehand
```

## 工作区与导出

```mermaid
flowchart LR
    API["DeepSeek API"] <--> CLI
    subgraph Container["Linux 容器"]
        CLI["FreeHand CLI"] --> Shell["Bash"]
    end
    CLI --> Home[("/freehand-home · 会话与配置")]
    Shell --> Work[("/work · 源码与依赖")]
    Shell -->|导出| Files["宿主机 ./exports"]
```

`--rm` 只删除退出的容器。按 [AGENTS.md](AGENTS.md) 的约定，FreeHand 在 `/work` 开发和测试，将成果复制到 `/exports/<项目名>/`。在宿主机打开 `./exports` 即可查看。

## 常用命令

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

## 预装环境

- Python 3.12、pip、Node.js LTS、npm、npx
- Playwright（Node.js）、Chromium 及浏览器运行依赖
- Bash、Git、curl、ripgrep、xz-utils、unzip
- ca-certificates、libatomic1、libstdc++6

临时脚本可直接用 `require('playwright')`。项目自带的 Playwright 若版本不同，可能需要另装匹配的浏览器。
