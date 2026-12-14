## 产品介绍

**3x-ui** 是一个开源的 Xray-core 服务器 Web 管理面板，提供简洁的多语言界面，用于部署、配置和监控各种代理与 VPN 协议，支持单台服务器到多节点部署。

## 主要功能

- **多协议入站**：VLESS、VMess、Trojan、Shadowsocks、WireGuard、AmneziaWG、TUIC v5、Hysteria2、MTProto、HTTP、SOCKS (Mixed)、Tunnel 与 TUN。
- **现代传输与安全**：TCP (Raw)、mKCP、WebSocket、gRPC、HTTPUpgrade、XHTTP，可配合 TLS、XTLS 和 REALITY 使用。
- **按客户端管理**：流量配额、到期日期、IP 限制、HWID 设备数限制、定时续期、实时在线状态，以及一键分享链接、二维码和订阅。
- **流量统计**：按入站、按客户端、按出站统计，并支持重置。
- **内置订阅服务器**：提供 raw、JSON 和 Clash 输出，依据客户端 User-Agent 自动选择。
- **多节点支持**：从单一面板管理与扩展到多台服务器，并可将入站克隆到其他节点。
- **出站与路由**：WARP、NordVPN、PIA、自定义路由规则、负载均衡器与出站代理链。
- **灵活的存储**：默认 SQLite，也可切换为 PostgreSQL。
- **14 种界面语言**，支持深色与浅色主题。

## 使用说明

- 本应用使用 `host` 网络模式运行，并授予 `NET_ADMIN`、`NET_RAW` 权限，用于内置 Fail2ban 的 IP 封禁；面板端口与节点端口直接监听在宿主机上，安装时填写的端口即为面板访问端口。
- 首次登录地址为 `http://<服务器IP>:<安装端口>/`，默认账号密码为 `admin` / `admin`。若复用已有数据库，以原配置为准；也可在容器内执行 `x-ui setting -show true` 查看当前配置。
- 首次登录后请立即在「面板设置」中修改用户名、密码，并建议开启两步验证（2FA）、修改面板路径与端口。
- 数据持久化目录：`db`（SQLite 数据库与面板配置）、`cert`（TLS 证书）、`acme`（acme.sh 续期状态），容器重建后不丢失。
- 新增入站端口无需改编排文件，直接在面板内创建即可；如使用云服务器，仍需在安全组放行对应端口。
