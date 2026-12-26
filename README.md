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

首次构建

```powershell
docker compose build
```

开启新会话

```powershell
docker compose run --rm freehand
```

## 常用命令

继续最近会话

```powershell
docker compose run --rm freehand -c
```

选择历史会话

```powershell
docker compose run --rm freehand --resume
```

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

`--rm` 在退出时删除容器，两个数据卷保留源码和会话。按 [AGENTS.md](AGENTS.md) 约定，成果导出到宿主机的 `./exports/<项目名>/`。

## 预装环境

- Python 3.12、pip、Node.js LTS、npm、npx
- Playwright（Node.js）、Chromium Headless Shell 及运行依赖
- Bash、Git、curl、ripgrep、xz-utils、unzip
