# FreeHand

启动 Docker Desktop，在本目录打开 PowerShell。首次使用前，在 `.env` 中填写 `DEEPSEEK_API_KEY`。

## 常用命令

首次构建镜像

```powershell
docker compose build
```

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
