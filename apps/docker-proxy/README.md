## 产品介绍

**Docker Proxy** 把 Docker Hub、GHCR、Quay、Kubernetes、MCR、Elastic、NVCR 等公共仓库统一收敛到一个本地加速端点，配合 HubCMD-UI 面板在线管理代理、搜索镜像并查看流量。

## 主要功能

- **多仓库统一加速**：按 Host 自动路由到上游仓库，服务端完成鉴权并流式转发；默认零磁盘缓存，可选落盘缓存。
- **HubCMD-UI 管理面板**：网页端管理 Registry、访问控制、服务参数与热重载；内置镜像搜索、容器管理与监控看板。
- **访问控制**：支持 IP 黑白名单与上游仓库账号鉴权，缓解 Docker Hub 限流并保护加速端点。
- **配置持久化**：配置保存在 ./config/go-proxy，缓存与面板数据保存在 ./data，升级不丢设置。

## 安装说明

- **Web UI 端口**（`PANEL_APP_PORT_HTTP`，默认 `30080`）：安装后访问 `http://服务器IP:<Web UI 端口>/admin`，默认账号 `root` / `admin@123`，请立即修改。
- **镜像加速端口**（`REGISTRY_PORT`，默认 `50000`）：Docker 客户端把 `http://服务器IP:50000` 配置为 registry mirror 即可使用。
- **管理 API Token / 会话签名密钥**：表单已给出随机默认值，可直接使用；若修改，请保证两个服务使用同一个 Token。Token 长度必须不少于 16 位，且不能是 `change-me`、`admin` 等占位符，否则 go-proxy 会拒绝启动。
- **出站代理**：默认关闭。若需经 HTTP 代理出网，请在安装后编辑 compose，为两个服务补充 `HTTP_PROXY`、`HTTPS_PROXY`、`NO_PROXY` 环境变量。

## 安全提示

- 面板服务挂载了 `/var/run/docker.sock`，相当于宿主机 root 权限；请勿把面板端口直接暴露到公网，建议置于反向代理与认证之后。
- 管理 API 端口（容器内 `5001`）未对外映射，仅由 HubCMD-UI 在容器网络内访问。
