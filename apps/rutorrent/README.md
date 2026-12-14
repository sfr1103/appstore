## 产品介绍

**ruTorrent** 是 rTorrent（强悍的命令行 BitTorrent 客户端）与 ruTorrent（网页界面）的组合，可在浏览器里完成种子的搜索、添加、监控与管理。由 LinuxServer.io 打包维护，支持 PUID/PGID 用户映射，方便处理宿主机与容器之间的文件权限。

## 主要功能

- **网页管理**：在浏览器里添加/暂停/删除种子，查看进度、速度、做种与连接详情
- **丰富插件**：内置 autotools、ratio、scheduler、RSS、seedingtime 等常用插件
- **权限映射**：通过 PUID/PGID 把容器进程映射到宿主用户，下载目录权限不打架
- **多架构**：支持 amd64、arm64、armv7
- **持久化**：配置与下载分别挂载 ./config、./downloads
- **BT/DHT 端口**：对外暴露 51413/tcp 与 6881/udp，便于他人连入做种

## 使用说明

安装完成后访问：

```
http://<服务器IP>:<网页端口>/
```

默认网页端口是 **80**。如果你的宿主机已被 Nginx/其他服务占用 80，请在安装时把「网页端口」改成别的（如 8080），容器内部仍监听 80。

> 首次运行会在下载目录下自动创建 `completed`、`incoming`、`watched` 三个子目录。

### 端口说明

| 端口 | 用途 | 是否对外 |
|---|---|---|
| 80（容器内） | ruTorrent 网页 UI | 是（本包映射） |
| 51413/tcp | BitTorrent 入站连接（做种） | 是（本包映射） |
| 6881/udp | DHT 网络 | 是（本包映射） |
| **5000（容器内）** | **rtorrent scgi 控制端口** | **否（本包不映射，见下）** |

**关于 5000 端口**：它是 rtorrent 与 ruTorrent（PHP）之间的**内部 scgi 控制通道**，通过容器内的 localhost 通信，**没有任何鉴权**。一旦发布到宿主机/公网，等于让别人无需密码就能控制你的所有种子。所以本包**没有映射它**——容器内 rtorrent 和 ruTorrent 在同一容器里，走 localhost 完全够用。

### 关于 PUID / PGID

本包把 PUID/PGID 固定为 **1000**（与 1Panel 官方 qbittorrent 应用一致），适合常见的 Linux 宿主机。

> 如果你把 `./config` 和 `./downloads` 放在属主不是 1000 的目录下，可能出现权限错误。这时请手动编辑 compose，把 PUID/PGID 改成你宿主目录的实际 UID/GID（`id 用户名` 可查）。

## ruTorrent 设置持久化提示

在 ruTorrent 的「设置」面板里改的配置，**只在本次 rtorrent 运行期间有效**；重启 rtorrent 后会按 `/config/rtorrent/rtorrent.rc` 恢复。要长期生效请直接改那个配置文件。

## ⚠️ 重要：镜像已弃用

**linuxserver/rutorrent 镜像已于 2025-03-22 标记为弃用（DEPRECATED）**，官方 README 建议迁移到 [crazy-max/docker-rtorrent-rutorrent](https://github.com/crazy-max/docker-rtorrent-rutorrent)。

本包仍使用当前的 linuxserver 镜像（可用，但不再更新）。如果你要长期使用，建议后续迁移到 crazy-max 的镜像——迁移时 `/config` 与 `/downloads` 目录结构类似，但具体配置项可能需调整。

## 安全提醒

- **BT 下载会占用上传带宽和连接数**，请遵守所在地法律与版权规定，仅下载你有权获取的内容。
- 公网暴露 Web UI 建议加反向代理鉴权，或只在内网 / VPN 使用。
- 5000 端口切勿对外映射。

## 许可

镜像由 LinuxServer.io 维护，ruTorrent 为其开源 Web UI。
