## 产品介绍

**HubProxy** 是一个基于 Go 的轻量级多功能加速代理，单域名即可同时提供 Docker 镜像加速、GitHub 文件加速、离线镜像包下载与镜像搜索。支持 Docker Hub、GHCR、GCR、Quay、registry.k8s.io 等符合 Registry API v2 标准的仓库，流式转发不落盘，常驻内存约 18MB。

## 主要功能

- **Docker 镜像加速**：单域名同时加速 Docker Hub、GHCR、GCR、Quay 与 registry.k8s.io，流式传输优化拉取速度。
- **GitHub 文件加速**：加速 Release、Raw 文件、api.github.com 调用与 git clone，并支持脚本嵌套加速。
- **离线镜像包**：在线把镜像打包成 tar 归档下载，支持单个与批量（默认上限 10 个）。
- **智能限流**：按客户端 IP 限流，默认 500 请求 / 3 小时；支持 IP 黑白名单，白名单不受限流影响。
- **仓库审计**：可配置仓库级白名单与黑名单，支持通配符，同时覆盖 GitHub 仓库与 Docker 镜像。
- **镜像搜索**：内置 Docker Hub 镜像搜索与标签浏览页面，可通过开关关闭前端。
- **配置热重载**：部分配置项改动后无需重启即可生效。
- **出站代理**：可配置 socks5（支持用户名密码认证）出站，让代理本身经由上游通道访问各仓库。

## 使用说明

- **Docker 镜像加速**：把原始镜像地址的域名换成面板地址即可。

  ```
  docker pull <面板地址>/nginx
  docker pull <面板地址>/ghcr.io/sky22333/hubproxy
  ```

  通过面板地址拉取后，离线包与镜像搜索页面也能正常工作。若要在 Docker 守护进程里全局配置镜像源，需在 `/etc/docker/daemon.json` 中把该地址作为 `registry-mirrors` 的一项（本应用不修改宿主机的 Docker 配置）。

- **GitHub 文件加速**：把完整原始链接拼在面板地址后面。

  ```
  https://<面板地址>/https://github.com/user/repo/releases/download/v1.0.0/file.tar.gz
  ```

- **配置分为两层**：
  - **环境变量（表单可改，重启生效）**：`ENABLE_FRONTEND`、`MAX_FILE_SIZE`、`RATE_LIMIT`、`RATE_PERIOD_HOURS`、`IP_WHITELIST`。
  - **配置文件（安装目录下 `data/config.toml`）**：仓库黑名单/白名单（`[access]`）、上游客器仓库映射（`[registries]`）、出站代理（`[access] proxy`）、token 缓存（`[tokenCache]`）、批量下载上限（`[download] maxImages`）。这部分没有环境变量入口，改完 `data/config.toml` 后重启容器即可。

- **反向代理必须传真实 IP**。应用用 `X-Forwarded-For` / `X-Real-IP` 识别访客，限流按客户端 IP 计算。若反代不传这两个头，所有访客会共用同一个限流额度，很快触发 429。Caddy 示例见官方 README。
- **默认白名单只有 127.0.0.1**。若面板端口只绑本机、前面有反代，反代来源一般就是本机/内网，可保留默认；若直接对公网开放，建议把管理 IP 加入白名单，或适当调高 `RATE_LIMIT`。
- **端口与容器侧保持一致**。程序监听端口由 `server.port` 或 `SERVER_PORT` 决定，本应用固定为 5000，只允许改宿主机端口。
