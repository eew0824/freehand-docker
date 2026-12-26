![FreeHand Docker](docs/banner.svg)

# FreeHand Docker

[简体中文](README.md) · **English**

![Docker Compose](https://img.shields.io/badge/Docker-Compose-2463ad?style=flat-square)
![Python 3.12](https://img.shields.io/badge/Python-3.12-356698?style=flat-square)
![Node.js LTS](https://img.shields.io/badge/Node.js-LTS-33734b?style=flat-square)
![Playwright Headless Shell](https://img.shields.io/badge/Playwright-Headless%20Shell-14756b?style=flat-square)

Run [Microsoft FreeHand](https://github.com/microsoft/FreeHand) with Docker Compose. The Web UI and CLI use the DeepSeek API by default.

[Quick start](#quick-start) · [Web UI](#web-ui) · [CLI](#cli) · [Project isolation](#project-isolation) · [Environment and updates](#environment-and-updates)

![The CLI and Web containers share a workspace, sessions and exports within each project](docs/architecture.svg)

## ![](docs/sections/quick-start.svg)Quick start

Start Docker Desktop. In PowerShell, run this from the repository root to create your configuration file.

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

Set `DEEPSEEK_API_KEY` in `.env`, then build the shared image. `DEEPSEEK_MODEL` defaults to `deepseek-flash`.

```powershell
docker compose build
```

## ![](docs/sections/web.svg)Web UI

Start the Web UI in the foreground. Press `Ctrl+C` to stop it.

```powershell
docker compose up web
```

Open the **full URL** printed in the terminal, including `?token=…`, in your local browser. Use the new URL after each restart. Keep the token and logs private.

On first launch, FreeHand reads the DeepSeek settings from `.env`. Saved model settings take precedence.

<details>
<summary>Run in the background</summary>

Start the service

```powershell
docker compose up -d web
```

Get the latest access URL

```powershell
docker compose logs web | Select-String 'token=' | Select-Object -Last 1
```

Stop the service

```powershell
docker compose stop web
```

</details>

## ![](docs/sections/cli.svg)CLI

Start a session

```powershell
docker compose run --rm freehand
```

Continue the last session

```powershell
docker compose run --rm freehand -c
```

Choose a previous session

```powershell
docker compose run --rm freehand --resume
```

## ![](docs/sections/workspaces.svg)Project isolation

Projects share the image and API key. Each has its own source files, sessions and export directory.

![Three projects use one image and export to separate folders under exports](docs/workspaces.svg)

Use `-p` to choose a **project name**. This example starts the Web UI for `demo`. By default, Compose uses the repository directory name.

```powershell
docker compose -p demo up web
```

[AGENTS.md](AGENTS.md) directs FreeHand to save results in `/exports/`. For this example, find them in `./exports/demo/` on your computer.

Include `-p demo` when viewing logs or stopping the service.

<details>
<summary>Open the same project in the CLI</summary>

Start a session

```powershell
docker compose -p demo run --rm freehand
```

Continue the last session

```powershell
docker compose -p demo run --rm freehand -c
```

The Web UI and CLI share the project's workspace and sessions. Avoid using the same session in both at once.

</details>

<details>
<summary>Run multiple Web projects at once</summary>

In a separate PowerShell window, choose a free port. The default is `8787`. Port `8788` is reserved for internal forwarding.

```powershell
$env:WEB_PORT = "8790"
```

Start a second project called `demo-2`

```powershell
docker compose -p demo-2 up web
```

</details>

<details>
<summary>Persistent data and migration</summary>

Two Docker volumes store source files and dependencies in `/work` and sessions and settings in `/freehand-home`. Reuse the same project name to reconnect to both volumes.

Before upgrading, stop the old containers. Rebuild the image and start the containers again. Existing exports stay in place. Choose new project names that do not match existing export directories.

</details>

## ![](docs/sections/environment.svg)Environment and updates

![Python, Node.js, Playwright, Git and Bash](docs/environment.svg)

The image includes Python 3.12 (pip), Node.js LTS (npm and npx), Playwright (Chromium Headless Shell), Git, Bash, curl, ripgrep, xz-utils and unzip.

Each CLI or Web container has a limit of 4 CPUs, 4 GiB of memory and 512 processes and threads combined. Swap is disabled.

<details>
<summary>Update FreeHand</summary>

Pull the base images and rebuild

```powershell
docker compose build --pull --no-cache
```

</details>

<details>
<summary>Change the Debian mirror</summary>

The build uses the official Debian HTTPS repositories by default. If downloads are slow, try the [Tsinghua mirror](https://mirrors.tuna.tsinghua.edu.cn/help/debian/).

```powershell
docker compose build --build-arg DEBIAN_MIRROR=https://mirrors.tuna.tsinghua.edu.cn
```

Custom mirrors must serve both `/debian` and `/debian-security`.

</details>

---

> This third-party Docker environment for Microsoft FreeHand is unaffiliated with Microsoft.
>
> Containers can access the network, your API key and the mounted export directory. Share only the sensitive information required for the task.
