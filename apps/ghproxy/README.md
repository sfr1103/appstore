## 产品介绍

**GHProxy** 是一个基于 Go 实现的高性能 GitHub 资源代理，用于加速 GitHub 仓库文件的拉取。支持 raw 文件、releases 与 archive 下载、git clone、脚本嵌套加速，以及 Docker Hub / GHCR 等镜像仓库的反代，内置黑白名单、IP 过滤、请求限流与带宽限速。

## 主要功能

- **多类型资源代理**：raw 文件、releases 下载、archive 打包、blob 页面与 git clone，其中 git clone 支持 Smart-Git 缓存模式。
- **镜像仓库反代**：可作为 Docker Hub 与 GHCR 的镜像源，支持开启认证与凭证透传。
- **脚本嵌套加速**：适配各类一键安装脚本，能处理脚本内已嵌套另一层代理地址的情况。
- **访问控制**：黑名单、白名单、IP 过滤、每分钟请求限流、总带宽与单连接带宽限速，另可开启 token 鉴权。
- **多前端主题**：内置 bootstrap、nebula、hub、design、metro、classic、mino、free 八种页面主题，也可切换到外部静态目录。
- **出站代理**：可配置 socks5 / http 出站，让代理本身经由上游通道访问 GitHub。
- **结构化日志**：日志写入数据目录并支持按大小轮转，级别可调（debug / info / warn / error / none）。

## 使用说明

- **配置方式是 config.toml，没有环境变量入口**。本应用启动后会在安装目录的 `data/config.toml` 生成/使用配置文件，修改后需重启容器生效。常用配置段：
  - `[server]`：监听端口（保持 8080，与端口映射的容器侧一致才能正常访问）、单文件大小上限 `sizeLimit`（MB）、内存上限 `memLimit`、CORS。
  - `[pages]`：`mode = "internal"` 用内置页面；`theme` 可切换为 `bootstrap` / `nebula` / `hub` / `design` / `metro` / `classic` / `mino` / `free`。
  - `[auth]`：开启后按 `method = "parameters"` 或 `"header"` 校验 `token`。
  - `[blacklist]` / `[whitelist]` / `[ipFilter]`：需把 `enabled` 改为 `true`，对应的 json 文件在容器内 `/data/ghproxy/config/` 下，未被数据目录覆盖，可由用户自行编辑。
  - `[rateLimit]`：请求频率与带宽限制，默认关闭。
  - `[docker]`：镜像反代开关与目标仓库（`dockerhub` / `ghcr` / custom），需要时再开。
- **使用方式**：把原始 GitHub 地址直接拼在面板地址后面即可，例如
  `https://<你的域名>/https://raw.githubusercontent.com/<user>/<repo>/main/<file>`，
  也支持省略协议写成 `https://<你的域名>/raw.githubusercontent.com/...`。
- **对外访问必须走域名或反代**。本应用返回的下载/克隆地址基于请求本身，不做固定站点地址拼接，但镜像仓库反代与 git clone 场景下建议配置 HTTPS 反向代理，并把面板端口只暴露给反代。
- **数据目录**：`data/config.toml`（配置）与 `data/log`（日志）。升级时保留这两个即可。
