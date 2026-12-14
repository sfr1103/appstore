## 产品介绍

**DecoTV** 是基于最新版 LunaTV 二次开发的开箱即用、跨平台影视聚合播放站（原 KatelyaTV）。它聚合多个资源站的搜索与播放，用 ArtPlayer 在浏览器播放 HLS，并额外提供多音轨切换、网页投屏、收藏同步、用户注册、弹幕、网盘搜索、服务端 FFmpeg 转存下载、直播、豆瓣/TMDB 信息增强与私人影库等能力。

## 主要功能

- **多源聚合**：一次搜索聚合多个 CMS 资源站，支持自定义资源站与分类
- **流畅播放**：内置 ArtPlayer + HLS.js，支持多音轨切换与网页投屏（Google Cast）
- **收藏与进度同步**：通过 Kvrocks/Redis/Upstash 多端同步
- **弹幕与网盘搜索**：集成弹弹play 弹幕库；可对接远程 PanSou 节点
- **私人影库**：接入 OpenList / 小雅 Alist / Emby / Jellyfin
- **直播与下载**：多直播源；浏览器分片下载与服务端 FFmpeg 转存

## 使用说明

安装完成后访问：

```
http://<服务器IP>:<端口>/
```

用安装时填写的**管理员账号 / 密码**登录，然后进入 `/admin` 管理后台填写你自己的资源站配置。

> **注意：本项目部署后是空壳应用，不内置任何播放源和直播源**，需要你自己收集并在后台「配置文件」中填写（支持标准苹果 CMS V10 API）。

### 两个容器

| 容器 | 作用 |
|---|---|
| `decotv-core` | 主应用（Next.js），对外提供网页与 API |
| `decotv-kvrocks` | Kvrocks 存储，保存收藏、播放记录、用户等 |

主应用通过 `depends_on` 等 Kvrocks 就绪后启动。

### 存储与持久化（重要）

- 存储类型固定为 **kvrocks**（对应本包自带的 Kvrocks 服务，官方推荐）
- Kvrocks 数据保存在**命名卷** `kvrocks-data` 中，卷名已绑定到本实例
- **不要删掉这个卷**，否则收藏、播放记录、用户数据全部丢失

> 为什么用命名卷而不是绑定宿主机目录？Kvrocks 的配置文件 `kvrocks.conf` 就放在数据目录 `/var/lib/kvrocks` 里，如果挂载一个空的宿主机目录会**把配置文件遮掉**，导致 Kvrocks 起不来。命名卷首次使用会自动从镜像复制配置文件，这是官方 compose 的做法。

### 反向代理

公网建议用 HTTPS 反向代理，并确保转发协议头，否则 HTTPS 下 Cookie 的 Secure 标记会出问题。Nginx 示例：

```nginx
proxy_set_header Host $http_host;
proxy_set_header X-Forwarded-Host $http_host;
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
```

## 更多配置

项目支持大量可选环境变量（TMDB、弹幕凭证、OpenList/Emby/Jellyfin、FFmpeg 下载、豆瓣代理等），大多也可以在 `/admin` 后台配置。需要时手动加到 compose 的 `decotv-core.environment`。

## 安全提醒

- **务必设置强密码**，默认关闭公网注册
- 本项目仅供学习与个人使用，请勿公开分享实例或用于商业用途
- 聚合的影视资源来自第三方站点，本站不存储任何视频，内容合法性由来源与使用者负责，请遵守所在地法律

## 许可

MIT License。
